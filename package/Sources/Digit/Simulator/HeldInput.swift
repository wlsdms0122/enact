//
//  HeldInput.swift
//  Digit
//
//  Created by JSilver on 12/23/26.
//

import FBSimulatorControl
import Foundation

/// What is down on the device through one connection, and the one way input goes to
/// it. A thing is down from when its down is tried until its up is sent, so an up
/// that failed can be sent again. The device reads a touch down where one already is
/// as that one moved, so what is down is refused another down before anything is sent.
actor HeldInput {
    private struct Contact {
        // MARK: - Property
        let edge: SimulatorHIDEdge
        /// What lifts it where it was last.
        let up: SimulatorHIDEvent
        
        var hasSecondFinger: Bool {
            if case .twoFingerTouch = up { true } else { false }
        }
        
        // MARK: - Initializer
        // MARK: - Public
        // MARK: - Private
    }
    
    /// Who has the finger. An operation takes it before it first waits, so of two that
    /// come at once the second is refused, and what a gesture touches with is no touch a
    /// phase can move.
    private enum Finger {
        case free
        case taken
        case down(Contact)
    }
    
    typealias Prepare = @Sendable () async throws -> Void
    typealias Send = @Sendable (SimulatorHIDEvent, SimulatorHIDDrain) async throws -> Void
    
    // MARK: - Property
    private let prepare: Prepare
    private let send: Send
    
    private var finger: Finger = .free
    private var pressed: [HardwareControl] = []
    /// What an operation has while it runs, whether or not it is down yet.
    private var taken: Set<HardwareControl> = []
    
    // MARK: - Initializer
    /// `prepare` comes before anything is put down, and never before it is let go of.
    init(prepare: @escaping Prepare = {}, send: @escaping Send) {
        self.prepare = prepare
        self.send = send
    }
    
    // MARK: - Public
    /// A down and a move return once they are sent, so moves follow a finger as
    /// fast as they come. An up returns once the device has had time to take it. The
    /// edge is where a down comes from, and the touch keeps it until its up.
    func touch(_ operation: TouchOperator, from edge: ScreenEdge? = nil) async throws {
        // The device reads the edge off every phase, not the down alone.
        let kept: SimulatorHIDEdge
        
        if operation.phase == .down {
            try takeFinger(else: "a touch is already down")
            
            do {
                try await prepare()
            } catch {
                finger = .free
                
                throw error
            }
            
            kept = SimulatorHIDEdge(edge)
        } else {
            kept = try contact(for: operation).edge
        }
        
        finger = .down(Contact(edge: kept, up: Self.event(.up, of: operation, from: kept)))
        
        switch operation.phase {
        case .down, .move:
            do {
                try await send(Self.event(.down, of: operation, from: kept), .onClose)
            } catch {
                // Whether the finger is down after a send that failed is not
                // known, so it is lifted.
                if Self.isUnsupported(error) { finger = .free } else { _ = await liftTouch() }
                
                throw error
            }
        
        case .up:
            if let failure = await liftTouch() { throw failure }
        }
    }
    
    /// A gesture sent whole. The event ends in the up of its last touch. The sender
    /// lifts what a gesture that failed left, and says where it could not.
    func gesture(_ event: SimulatorHIDEvent, by operation: Operation) async throws {
        try takeFinger(else: "\(operation.rawValue) touches the screen, and a touch is still down")
        
        do {
            try await prepare()
            try await send(event, .perEvent)
        } catch {
            if case .cleanupFailed? = error as? SimulatorHIDError {
                finger = .down(Contact(edge: .none, up: event.subEvents?.last ?? event))
            } else {
                finger = .free
            }
            
            throw error
        }
        
        finger = .free
    }
    
    func press(_ control: HardwareControl, _ phase: PressPhase) async throws {
        switch phase {
        case .down:
            try take([control])
            defer { taken.remove(control) }
            
            try await prepare()
            
            do {
                try await put(control, .onClose)
            } catch {
                _ = await lift([control])
                
                throw error
            }
        
        case .up:
            guard pressed.contains(control) else {
                throw DigitError.outOfPhase(reason: "\(control.name) is not down, so it cannot go up")
            }
            
            if let failure = await lift([control]) { throw failure }
        }
    }
    
    /// The controls go down in order and up in reverse, however the press ends. The
    /// last is the one pressed, and the ones before it are held for it.
    func press(_ controls: [HardwareControl], for duration: Duration = .zero) async throws {
        try take(controls)
        defer { taken.subtract(controls) }
        
        try await prepare()
        
        do {
            for control in controls where !pressed.contains(control) {
                try await put(control, control == controls.last ? .onClose : .perEvent)
            }
            
            if duration > .zero { try await Task.sleep(for: duration) }
        } catch {
            _ = await lift(controls)
            
            throw error
        }
        
        if let failure = await lift(controls) { throw failure }
    }
    
    func release() async throws {
        let failures = [await liftTouch(), await lift(pressed)]
        
        if let failure = failures.compactMap({ failure in failure }).first { throw failure }
    }
    
    func releaseKeys() async throws {
        if let failure = await lift(pressed.filter(\.isKey)) { throw failure }
    }
    
    /// Typing taps the screen and presses keys as it finds them, so it starts with
    /// neither a touch nor a key down.
    func refuseTyping() throws {
        guard case .free = finger else {
            throw DigitError.outOfPhase(reason: "type-text touches the screen, and a touch is still down")
        }
        
        guard let held = (pressed + taken).first(where: \.isKey) else { return }
        
        throw DigitError.outOfPhase(reason: "type-text presses keys, and \(held.name) is still down")
    }
    
    // MARK: - Private
    private static func event(
        _ direction: SimulatorHIDDirection,
        of operation: TouchOperator,
        from edge: SimulatorHIDEdge
    ) -> SimulatorHIDEvent {
        guard let secondPoint = operation.secondPoint else {
            return .touch(direction: direction, x: operation.point.x, y: operation.point.y, edge: edge)
        }
        
        return .twoFingerTouch(
            direction: direction,
            finger1: CGPoint(x: operation.point.x, y: operation.point.y),
            finger2: CGPoint(x: secondPoint.x, y: secondPoint.y)
        )
    }
    
    private static func isUnsupported(_ error: any Error) -> Bool {
        (error as? SimulatorHIDError)?.isUnsupported == true
    }
    
    private func takeFinger(else reason: String) throws {
        guard case .free = finger else { throw DigitError.outOfPhase(reason: reason) }
        
        finger = .taken
    }
    
    /// The touch a move or an up is of.
    private func contact(for operation: TouchOperator) throws -> Contact {
        guard case let .down(contact) = finger else {
            throw DigitError.outOfPhase(reason: "no touch is down, so none can \(operation.phase == .move ? "move" : "go up")")
        }
        
        guard contact.hasSecondFinger == (operation.secondPoint != nil) else {
            throw DigitError.outOfPhase(
                reason: "the touch that is down has \(contact.hasSecondFinger ? "two fingers" : "one finger"), which it keeps until it goes up"
            )
        }
        
        return contact
    }
    
    private func take(_ controls: [HardwareControl]) throws {
        if let held = controls.first(where: { control in pressed.contains(control) || taken.contains(control) }) {
            throw DigitError.outOfPhase(reason: "\(held.name) is already down")
        }
        
        taken.formUnion(controls)
    }
    
    private func put(_ control: HardwareControl, _ drain: SimulatorHIDDrain) async throws {
        pressed.append(control)
        
        do {
            try await send(control.event(.down), drain)
        } catch {
            if Self.isUnsupported(error) { pressed.removeAll { held in held == control } }
            
            throw error
        }
    }
    
    /// The finger of a gesture is the gesture's to lift. It is taken while it lifts, so
    /// what comes meanwhile is neither moved nor forgotten with it.
    private func liftTouch() async -> (any Error)? {
        guard case let .down(contact) = finger else { return nil }
        
        finger = .taken
        
        let failure = await lift(contact.up)
        
        finger = failure == nil ? .free : .down(contact)
        
        return failure
    }
    
    /// The last down goes up first, and each whatever became of the others.
    private func lift(_ controls: [HardwareControl]) async -> (any Error)? {
        var failure: (any Error)?
        
        for control in pressed.reversed() where controls.contains(control) {
            if let refused = await lift(control.event(.up)) {
                failure = failure ?? refused
            } else {
                pressed.removeAll { held in held == control }
            }
        }
        
        return failure
    }
    
    /// Sent in a cancelled task as well.
    private func lift(_ event: SimulatorHIDEvent) async -> (any Error)? {
        let send = send
        
        return await Task {
            do {
                try await send(event, .perEvent)
                
                return nil
            } catch let error as SimulatorHIDError where error.isDisconnected {
                return nil
            } catch {
                return error
            }
        }.value
    }
}
