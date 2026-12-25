//
//  InputSequence.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

// The events of one operation on a window, in the order an application is sent them. What
// is let go of at the end of every operation, the modifiers and the window being key, is
// not among them.
struct InputSequence {
    // MARK: - Property
    private static let gap: Duration = .milliseconds(20)
    private static let wake: Duration = .milliseconds(30)
    
    // Where a press that only wakes the window is spent. A window that can be resized takes
    // hold of its edge from a little outside it, and a press there comes to what is pressed
    // next as well.
    private static let outside = Point(x: -10_000, y: -10_000)
    
    // The furthest one turn of the wheel goes, in points.
    private static let turn = 80
    
    // Whether the window has the person's keys already.
    private let isKey: Bool
    
    // MARK: - Initializer
    init(isKey: Bool) {
        self.isKey = isKey
    }
    
    // MARK: - Public
    func click(_ operation: ClickOperator) -> [TimedEvent] {
        let modifiers = Set(operation.modifiers)
        let clicks = (1...operation.count).flatMap { count in
            [WindowEvent.ButtonPhase.down, .up].map { phase in
                WindowEvent.button(operation.button, phase, at: operation.point, count: count, modifiers: modifiers)
            }
        }
        
        return woken() + held(operation.modifiers) + spaced(clicks)
    }
    
    func drag(_ operation: DragPointerOperator) -> [TimedEvent] {
        let modifiers = Set(operation.modifiers)
        let path = FingerPath(start: operation.stroke.start, end: operation.stroke.end)
        let duration = operation.stroke.duration
        
        // As often as the gap, and no more than once a point.
        let count = max(1, Int(min(duration / 0.02, path.length)))
        let event = { (phase: WindowEvent.ButtonPhase, point: Point) in
            WindowEvent.button(operation.button, phase, at: point, count: 1, modifiers: modifiers)
        }
        let moves = (1...count).map { index in
            TimedEvent(
                wait: .seconds(duration / Double(count)),
                event: event(.dragged, index == count ? path.end : path.point(at: Double(index) / Double(count))),
                isAsked: true
            )
        }
        
        return woken()
            + held(operation.modifiers)
            + spaced([event(.down, path.start)])
            + moves
            + spaced([event(.up, path.end)])
    }
    
    func scroll(_ operation: ScrollOperator) -> [TimedEvent] {
        let count = (max(abs(operation.dx), abs(operation.dy)) + Self.turn - 1) / Self.turn
        let turns = (1...count).map { index in
            WindowEvent.wheel(
                dx: operation.dx * index / count - operation.dx * (index - 1) / count,
                dy: operation.dy * index / count - operation.dy * (index - 1) / count,
                at: operation.point
            )
        }
        
        return told() + spaced(turns)
    }
    
    func press(_ code: UInt16, holding modifiers: [Modifier]) -> [TimedEvent] {
        told() + held(modifiers) + spaced(strike(code, holding: Set(modifiers)))
    }
    
    func insert(_ text: String) -> [TimedEvent] {
        let keyboard = MacKeyboard()
        
        return told() + spaced(text.flatMap { character in
            switch character {
            case "\n", "\r", "\r\n":
                strike(keyboard.returnKey)
            
            case "\t":
                strike(keyboard.tab)
            
            default:
                [true, false].map { isDown in WindowEvent.text(String(character), isDown: isDown) }
            }
        })
    }
    
    // MARK: - Private
    private func told() -> [TimedEvent] {
        isKey ? [] : [TimedEvent(wait: .zero, event: .keyWindow(true), isAsked: false)]
    }
    
    // Told that it is key, the window takes the next press only to wake.
    private func woken() -> [TimedEvent] {
        guard !isKey else { return [] }
        
        return told() + [WindowEvent.ButtonPhase.down, .up].map { phase in
            TimedEvent(
                wait: phase == .down ? Self.wake : Self.gap,
                event: .button(.left, phase, at: Self.outside, count: 1, modifiers: []),
                isAsked: false
            )
        }
    }
    
    // The modifiers going down one after another, each once.
    private func held(_ modifiers: [Modifier]) -> [TimedEvent] {
        var held: Set<Modifier> = []
        
        return spaced(modifiers.compactMap { modifier in
            guard held.insert(modifier).inserted else { return nil }
            
            return .modifier(modifier, isDown: true, held: held)
        })
    }
    
    private func strike(_ code: UInt16, holding modifiers: Set<Modifier> = []) -> [WindowEvent] {
        [true, false].map { isDown in .key(code, isDown: isDown, modifiers: modifiers) }
    }
    
    private func spaced(_ events: [WindowEvent]) -> [TimedEvent] {
        events.map { event in TimedEvent(wait: Self.gap, event: event, isAsked: true) }
    }
}
