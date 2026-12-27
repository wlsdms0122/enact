//
//  InputSequence.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

/// The events of one operation on a window, in the order an application is sent them. What
/// is let go of at the end of every operation, the modifiers and the window being key, is
/// not among them.
struct InputSequence {
    // MARK: - Property
    private static let gap: Duration = .milliseconds(20)
    private static let wake: Duration = .milliseconds(30)
    
    /// Where a press that only wakes the window is spent. A window that can be resized takes
    /// hold of its edge from a little outside it, and a press there comes to what is pressed
    /// next as well.
    private static let outside = Point(x: -10_000, y: -10_000)
    
    /// The furthest one turn of the wheel goes, in points.
    private static let turn = 80
    
    /// Whether the window has the person's keys already.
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
        let event = { (phase: WindowEvent.ButtonPhase, point: Point) in
            WindowEvent.button(operation.button, phase, at: point, count: 1, modifiers: modifiers)
        }
        
        var moves: [TimedEvent] = []
        var end = operation.path.start
        // Nothing is sent of a pointer that rests, so what comes next waits for it.
        var rest: Duration = .zero
        
        for (leg, step) in zip(operation.path.legs, operation.path.steps) {
            guard leg.length > 0 else {
                rest += .seconds(step.duration)
                
                continue
            }
            
            // As often as the gap, and no more than once a point.
            let count = max(1, Int(min(step.duration / 0.02, leg.length)))
            
            moves += (1...count).map { index in
                TimedEvent(
                    wait: .seconds(step.duration / Double(count)) + (index == 1 ? rest : .zero),
                    event: event(.dragged, index == count ? leg.end : leg.point(at: Double(index) / Double(count))),
                    isAsked: true
                )
            }
            end = leg.end
            rest = .zero
        }
        
        return woken()
            + held(operation.modifiers)
            + spaced([event(.down, operation.path.start)])
            + moves
            + [TimedEvent(wait: rest + Self.gap, event: event(.up, end), isAsked: true)]
    }
    
    func scroll(_ operation: ScrollOperator) -> [TimedEvent] {
        let modifiers = Set(operation.modifiers)
        let count = (max(abs(operation.dx), abs(operation.dy)) + Self.turn - 1) / Self.turn
        let turns = (1...count).map { index in
            WindowEvent.wheel(
                dx: operation.dx * index / count - operation.dx * (index - 1) / count,
                dy: operation.dy * index / count - operation.dy * (index - 1) / count,
                at: operation.point,
                modifiers: modifiers
            )
        }
        
        return told() + held(operation.modifiers) + spaced(turns)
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
    
    /// Told that it is key, the window takes the next press only to wake.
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
    
    /// The modifiers going down one after another, each once.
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
