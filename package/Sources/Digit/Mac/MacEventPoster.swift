//
//  MacEventPoster.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Carbon.HIToolbox
import CoreGraphics
import Foundation

struct MacEventPoster: EventPoster {
    // MARK: - Property
    /// What macOS itself says of a key, beside the modifiers.
    private static let keyFlags: CGEventFlags = [.maskNumericPad, .maskSecondaryFn]
    
    private let macPrivate = MacPrivate()
    
    // MARK: - Initializer
    // MARK: - Public
    func prepare() throws {
        try macPrivate.refuseMissing()
    }
    
    func post(_ event: WindowEvent, to target: WindowTarget) throws {
        if case let .keyWindow(isKey) = event {
            return try macPrivate.tell(target.process, thatWindow: target.window, isKey: isKey)
        }
        
        try made(of: event, in: target)?.postToPid(target.process)
        try waitUntilTaken()
    }
    
    /// The event of macOS that says one of a window, which is sent nowhere. Nil for one that
    /// macOS has no event for.
    func made(of event: WindowEvent, in target: WindowTarget) throws -> CGEvent? {
        switch event {
        case .keyWindow:
            return nil
        
        case let .button(button, phase, point, count, modifiers):
            let made = CGEvent(
                mouseEventSource: nil,
                mouseType: type(of: button, phase),
                mouseCursorPosition: place(of: point, in: target),
                mouseButton: self.button(button)
            )
            
            made?.setIntegerValueField(.mouseEventClickState, value: Int64(count))
            made?.flags = flags(modifiers)
            
            return try aimed(made, at: point, in: target)
        
        case let .wheel(dx, dy, point, modifiers):
            // macOS counts what is above and to the left of what is shown as positive.
            let made = CGEvent(
                scrollWheelEvent2Source: nil,
                units: .pixel,
                wheelCount: 2,
                wheel1: Int32(-dy),
                wheel2: Int32(-dx),
                wheel3: 0
            )
            
            made?.location = place(of: point, in: target)
            made?.flags = flags(modifiers)
            
            return try aimed(made, at: point, in: target)
        
        case let .modifier(modifier, isDown, held):
            let made = CGEvent(keyboardEventSource: nil, virtualKey: key(modifier), keyDown: isDown)
            
            made?.flags = flags(held)
            
            return try there(made)
        
        case let .key(code, isDown, modifiers):
            let made = CGEvent(keyboardEventSource: nil, virtualKey: code, keyDown: isDown)
            
            made?.flags = try ownFlags(of: code).union(flags(modifiers))
            
            return try there(made)
        
        case let .text(text, isDown):
            let made = CGEvent(keyboardEventSource: nil, virtualKey: 0, keyDown: isDown)
            let units = Array(text.utf16)
            
            made?.flags = []
            made?.keyboardSetUnicodeString(stringLength: units.count, unicodeString: units)
            
            return try there(made)
        }
    }
    
    // MARK: - Private
    /// Comes back once the window server has taken what was posted before. Posting only leaves
    /// an event for it, and it drops one that it comes to after the process that posted it has
    /// ended. It is asked over the port events are posted to, which it serves in order.
    private func waitUntilTaken() throws {
        var count: UInt32 = 0
        let answer = CGGetEventTapList(0, nil, &count)
        
        guard answer == .success else {
            throw DigitError.commandFailed(
                command: "input",
                message: "macOS did not say that it took the input (\(answer.rawValue))"
            )
        }
    }
    
    private func aimed(_ event: CGEvent?, at point: Point, in target: WindowTarget) throws -> CGEvent {
        let event = try there(event)
        
        try macPrivate.aim(event, at: CGPoint(x: point.x, y: point.y), of: target.window)
        
        return event
    }
    
    private func there(_ event: CGEvent?) throws -> CGEvent {
        guard let event else {
            throw DigitError.commandFailed(command: "input", message: "macOS made no event of it")
        }
        
        return event
    }
    
    /// A new event has the flags the person's keys left as well, but for one of a source with
    /// a state of its own. That one is only read: what posting it does to the person's keys
    /// is not measured.
    private func ownFlags(of code: CGKeyCode) throws -> CGEventFlags {
        let source = CGEventSource(stateID: .privateState)
        let made = source.flatMap { source in CGEvent(keyboardEventSource: source, virtualKey: code, keyDown: true) }
        
        return try there(made).flags.intersection(Self.keyFlags)
    }
    
    private func place(of point: Point, in target: WindowTarget) -> CGPoint {
        CGPoint(x: target.origin.x + point.x, y: target.origin.y + point.y)
    }
    
    private func button(_ button: PointerButton) -> CGMouseButton {
        switch button {
        case .left: .left
        case .right: .right
        case .middle: .center
        }
    }
    
    private func type(of button: PointerButton, _ phase: WindowEvent.ButtonPhase) -> CGEventType {
        switch (button, phase) {
        case (.left, .down): .leftMouseDown
        case (.left, .dragged): .leftMouseDragged
        case (.left, .up): .leftMouseUp
        case (.right, .down): .rightMouseDown
        case (.right, .dragged): .rightMouseDragged
        case (.right, .up): .rightMouseUp
        case (.middle, .down): .otherMouseDown
        case (.middle, .dragged): .otherMouseDragged
        case (.middle, .up): .otherMouseUp
        }
    }
    
    private func key(_ modifier: Modifier) -> CGKeyCode {
        switch modifier {
        case .shift: CGKeyCode(kVK_Shift)
        case .control: CGKeyCode(kVK_Control)
        case .option: CGKeyCode(kVK_Option)
        case .command: CGKeyCode(kVK_Command)
        }
    }
    
    private func flags(_ modifiers: Set<Modifier>) -> CGEventFlags {
        modifiers.reduce(into: []) { flags, modifier in
            switch modifier {
            case .shift: flags.insert(.maskShift)
            case .control: flags.insert(.maskControl)
            case .option: flags.insert(.maskAlternate)
            case .command: flags.insert(.maskCommand)
            }
        }
    }
}
