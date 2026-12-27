//
//  HeldInputTests.swift
//  DigitTests
//
//  Created by JSilver on 12/23/26.
//

@testable import Digit
import FBSimulatorControl
import Foundation
import os
import Testing

@Suite("What is down is kept, and let go of")
struct HeldInputTests {
    private struct Refused: Error {}
    
    private actor Wire {
        // MARK: - Property
        private(set) var sent: [SimulatorHIDEvent] = []
        private(set) var drained: [Bool] = []
        
        private let failing: Set<Int>
        private let failure: any Error
        private let cancelling: Int?
        
        // MARK: - Initializer
        /// The sends, counted from 0, that fail, and the one its task is cancelled in.
        init(failing: Set<Int> = [], with failure: any Error = Refused(), cancelling: Int? = nil) {
            self.failing = failing
            self.failure = failure
            self.cancelling = cancelling
        }
        
        // MARK: - Public
        func send(_ event: SimulatorHIDEvent, _ drain: SimulatorHIDDrain) throws {
            try Task.checkCancellation()
            
            sent.append(event)
            drained.append(drain == .perEvent)
            
            if failing.contains(sent.count - 1) { throw failure }
            
            if sent.count - 1 == cancelling {
                withUnsafeCurrentTask { task in task?.cancel() }
                
                throw CancellationError()
            }
        }
        
        // MARK: - Private
    }
    
    // MARK: - Property
    private let start = Point(x: 200, y: 600)
    private let end = Point(x: 200, y: 400)
    
    // MARK: - Initializer
    // MARK: - Test
    @Test("a touch is sent phase by phase, and only its up waits for the device")
    func touchIsSentPhaseByPhase() async throws {
        // Given
        let wire = Wire()
        let sut = HeldInput { event, drain in try await wire.send(event, drain) }
        
        // When
        try await sut.touch(TouchOperator(.down, at: start))
        try await sut.touch(TouchOperator(.move, at: end))
        try await sut.touch(TouchOperator(.up, at: end))
        
        // Then
        #expect(await wire.sent == [
            .touch(direction: .down, x: 200, y: 600),
            .touch(direction: .down, x: 200, y: 400),
            .touch(direction: .up, x: 200, y: 400)
        ])
        #expect(await wire.drained == [false, false, true])
    }
    
    @Test("a move or an up with no touch down is refused and sends nothing", arguments: [TouchPhase.move, .up])
    func phaseWithNoTouchDownIsRefused(_ phase: TouchPhase) async {
        // Given
        let wire = Wire()
        let sut = HeldInput { event, drain in try await wire.send(event, drain) }
        
        // When
        let refusal = await #expect(throws: DigitError.self) { try await sut.touch(TouchOperator(phase, at: start)) }
        
        // Then
        #expect(refusal?.refusesArgument == true)
        #expect(await wire.sent.isEmpty)
    }
    
    @Test("while a touch is down another down, another count of fingers and a whole gesture are refused")
    func nothingElseTouchesWhileATouchIsDown() async throws {
        // Given
        let wire = Wire()
        let sut = HeldInput { event, drain in try await wire.send(event, drain) }
        
        try await sut.touch(TouchOperator(.down, at: start))
        
        // When / Then
        await #expect(throws: DigitError.self) { try await sut.touch(TouchOperator(.down, at: end)) }
        await #expect(throws: DigitError.self) { try await sut.touch(TouchOperator(.move, at: end, and: start)) }
        await #expect(throws: DigitError.self) { try await sut.gesture(.tapAt(x: 1, y: 2), by: .tap) }
        #expect(await wire.sent.count == 1)
        
        // When
        try await sut.touch(TouchOperator(.up, at: start))
        
        // Then
        try await sut.gesture(.tapAt(x: 1, y: 2), by: .tap)
    }
    
    @Test("a touch from an edge keeps the edge until its up")
    func edgeIsKept() async throws {
        // Given
        let wire = Wire()
        let sut = HeldInput { event, drain in try await wire.send(event, drain) }
        
        // When
        try await sut.touch(TouchOperator(.down, at: start), from: .bottom)
        try await sut.touch(TouchOperator(.move, at: end))
        try await sut.touch(TouchOperator(.up, at: end))
        try await sut.touch(TouchOperator(.down, at: start))
        
        // Then
        #expect(await wire.sent == [
            .touch(direction: .down, x: 200, y: 600, edge: .bottom),
            .touch(direction: .down, x: 200, y: 400, edge: .bottom),
            .touch(direction: .up, x: 200, y: 400, edge: .bottom),
            .touch(direction: .down, x: 200, y: 600)
        ])
    }
    
    @Test("a touch whose send failed is lifted, and the next one starts afresh")
    func failedTouchIsLifted() async throws {
        // Given
        let wire = Wire(failing: [1])
        let sut = HeldInput { event, drain in try await wire.send(event, drain) }
        
        try await sut.touch(TouchOperator(.down, at: start))
        
        // When
        await #expect(throws: Refused.self) { try await sut.touch(TouchOperator(.move, at: end)) }
        
        // Then
        #expect(await wire.sent.last == .touch(direction: .up, x: 200, y: 400))
        await #expect(throws: DigitError.self) { try await sut.touch(TouchOperator(.move, at: end)) }
        try await sut.touch(TouchOperator(.down, at: start))
    }
    
    @Test("a key goes down once, and up only from down")
    func keyGoesDownOnce() async throws {
        // Given
        let wire = Wire()
        let sut = HeldInput { event, drain in try await wire.send(event, drain) }
        
        // When / Then
        await #expect(throws: DigitError.self) { try await sut.press(.key(4), .up) }
        try await sut.press(.key(4), .down)
        await #expect(throws: DigitError.self) { try await sut.press(.key(4), .down) }
        try await sut.press(.key(4), .up)
        #expect(await wire.sent == [.keyboard(direction: .down, keyCode: 4), .keyboard(direction: .up, keyCode: 4)])
    }
    
    @Test("a release lifts the fingers where they were and the keys last down first, once")
    func releaseLetsGoOfEverything() async throws {
        // Given
        let wire = Wire()
        let sut = HeldInput { event, drain in try await wire.send(event, drain) }
        
        try await sut.press(.key(225), .down)
        try await sut.press(.key(4), .down)
        try await sut.touch(TouchOperator(.down, at: start, and: end))
        
        // When
        try await sut.release()
        try await sut.release()
        
        // Then
        #expect(await wire.sent.dropFirst(3) == [
            .twoFingerTouch(direction: .up, finger1: CGPoint(x: 200, y: 600), finger2: CGPoint(x: 200, y: 400)),
            .keyboard(direction: .up, keyCode: 4),
            .keyboard(direction: .up, keyCode: 225)
        ])
        #expect(await wire.drained.last == true)
    }
    
    @Test("a release goes on past one that fails and tells it, in a cancelled task too")
    func releaseGoesOnPastAFailure() async throws {
        // Given
        let wire = Wire(failing: [2])
        let sut = HeldInput { event, drain in try await wire.send(event, drain) }
        
        try await sut.press(.key(225), .down)
        try await sut.touch(TouchOperator(.down, at: start))
        
        // When
        let releasing = Task {
            withUnsafeCurrentTask { task in task?.cancel() }
            
            try await sut.release()
        }
        
        // Then
        await #expect(throws: Refused.self) { try await releasing.value }
        #expect(await wire.sent.last == .keyboard(direction: .up, keyCode: 225))
    }
    
    @Test("what an up failed to lift is still down, and the next release lifts it")
    func failedUpIsSentAgain() async throws {
        // Given
        let wire = Wire(failing: [2, 3, 4])
        let sut = HeldInput { event, drain in try await wire.send(event, drain) }
        
        try await sut.press(.key(225), .down)
        try await sut.touch(TouchOperator(.down, at: start))
        
        // When
        await #expect(throws: Refused.self) { try await sut.touch(TouchOperator(.up, at: end)) }
        await #expect(throws: Refused.self) { try await sut.release() }
        try await sut.release()
        try await sut.release()
        
        // Then
        #expect(await wire.sent.dropFirst(5) == [
            .touch(direction: .up, x: 200, y: 400),
            .keyboard(direction: .up, keyCode: 225)
        ])
    }
    
    @Test("a press holds the keys before the last for it, each once, and lets go of them in reverse")
    func pressHoldsKeys() async throws {
        // Given
        let wire = Wire()
        let sut = HeldInput { event, drain in try await wire.send(event, drain) }
        
        // When
        try await sut.press([.key(227), .key(225), .key(225), .key(4)])
        
        // Then
        #expect(await wire.sent == [
            .keyboard(direction: .down, keyCode: 227),
            .keyboard(direction: .down, keyCode: 225),
            .keyboard(direction: .down, keyCode: 4),
            .keyboard(direction: .up, keyCode: 4),
            .keyboard(direction: .up, keyCode: 225),
            .keyboard(direction: .up, keyCode: 227)
        ])
        #expect(await wire.drained == [true, true, false, true, true, true])
    }
    
    @Test("a press cancelled at any of its downs leaves no key down", arguments: [0, 1])
    func cancelledPressLetsGo(_ down: Int) async throws {
        // Given
        let wire = Wire(cancelling: down)
        let sut = HeldInput { event, drain in try await wire.send(event, drain) }
        
        // When
        let pressing = Task { try await sut.press([.key(225), .key(4)]) }
        
        // Then
        await #expect(throws: CancellationError.self) { try await pressing.value }
        #expect(await wire.sent.count == (down + 1) * 2)
        #expect(await wire.sent.last == .keyboard(direction: .up, keyCode: 225))
        try await sut.refuseTyping()
    }
    
    @Test("while a key is down, a press of it and typing are refused")
    func heldKeyRefusesPresses() async throws {
        // Given
        let wire = Wire()
        let sut = HeldInput { event, drain in try await wire.send(event, drain) }
        
        try await sut.press(.key(225), .down)
        
        // When / Then
        await #expect(throws: DigitError.self) { try await sut.press([.key(225), .key(4)]) }
        await #expect(throws: DigitError.self) { try await sut.refuseTyping() }
        try await sut.press([.key(4)])
        #expect(await wire.sent.count == 3)
    }
    
    @Test("a gesture leaves nothing down, whether or not it was sent, but where the sender could not lift it")
    func gestureLeavesNothingDown() async throws {
        // Given
        let tap = SimulatorHIDEvent.tapAt(x: 1, y: 2)
        let stuck = SimulatorHIDError.cleanupFailed(cause: Refused(), failures: [Refused()])
        let failures: [any Error] = [Refused(), stuck]
        var refused: [Bool] = []
        
        // When
        for failure in failures {
            let wire = Wire(failing: [0], with: failure)
            let sut = HeldInput { event, drain in try await wire.send(event, drain) }
            
            _ = try? await sut.gesture(tap, by: .tap)
            
            do {
                try await sut.gesture(tap, by: .tap)
                refused.append(false)
            } catch {
                refused.append(true)
                try await sut.release()
                #expect(await wire.sent.last == .touch(direction: .up, x: 1, y: 2))
            }
        }
        
        // Then
        #expect(refused == [false, true])
    }
    
    @Test("a down the device takes none of is not down, and what a lost connection held is let go of")
    func whatNeverArrivedIsNotDown() async throws {
        // Given
        let untaken = Wire(failing: [0], with: SimulatorHIDError.notImplementedOnDTUHIDTransport(operation: "apple-pay"))
        let lost = Wire(failing: [1], with: SimulatorHIDError.clientDisposed)
        let refused = HeldInput { event, drain in try await untaken.send(event, drain) }
        let dropped = HeldInput { event, drain in try await lost.send(event, drain) }
        
        // When
        await #expect(throws: SimulatorHIDError.self) { try await refused.press(.button(.applePay), .down) }
        try await dropped.press(.key(4), .down)
        try await dropped.press(.key(4), .up)
        
        // Then
        #expect(await untaken.sent.count == 1)
        try await refused.press(.button(.applePay), .down)
        try await dropped.press(.key(4), .down)
    }
    
    @Test("a two-finger gesture that could not be lifted is lifted by two fingers alone")
    func stuckGestureKeepsItsFingers() async throws {
        // Given
        let wire = Wire(failing: [0], with: SimulatorHIDError.cleanupFailed(cause: Refused(), failures: [Refused()]))
        let sut = HeldInput { event, drain in try await wire.send(event, drain) }
        let drag = SimulatorHIDEvent.twoFingerDrag(
            FingerPath(start: start, end: end),
            FingerPath(start: Point(x: 100, y: 600), end: Point(x: 100, y: 400)),
            duration: 0.1,
            delta: 100,
            hold: 0
        )
        
        // When
        _ = try? await sut.gesture(drag, by: .twoFingerDrag)
        
        // Then
        await #expect(throws: DigitError.self) { try await sut.touch(TouchOperator(.up, at: end)) }
        try await sut.touch(TouchOperator(.up, at: end, and: start))
    }
    
    @Test("a button goes down and up as a key does, and holds back a press of it alone")
    func buttonIsHeld() async throws {
        // Given
        let wire = Wire()
        let sut = HeldInput { event, drain in try await wire.send(event, drain) }
        
        // When
        try await sut.press(.button(.side), .down)
        
        // Then
        await #expect(throws: DigitError.self) { try await sut.press([.button(.side)]) }
        await #expect(throws: DigitError.self) { try await sut.press(.button(.home), .up) }
        try await sut.press([.button(.home)])
        try await sut.refuseTyping()
        try await sut.release()
        #expect(await wire.sent == [
            .button(direction: .down, button: .sideButton),
            .button(direction: .down, button: .homeButton),
            .button(direction: .up, button: .homeButton),
            .button(direction: .up, button: .sideButton)
        ])
    }
    
    @Test("a press held for a time that is cancelled is let go of at once")
    func cancelledHoldLetsGo() async throws {
        // Given
        let wire = Wire()
        let sut = HeldInput { event, drain in try await wire.send(event, drain) }
        let clock = ContinuousClock()
        let start = clock.now
        
        // When
        let holding = Task { try await sut.press([.button(.side)], for: .seconds(60)) }
        
        while await wire.sent.isEmpty { try await Task.sleep(for: .milliseconds(5)) }
        holding.cancel()
        
        // Then
        await #expect(throws: CancellationError.self) { try await holding.value }
        #expect(await wire.sent.last == .button(direction: .up, button: .sideButton))
        #expect(clock.now - start < .seconds(30))
    }
    
    @Test("while a gesture has the finger no phase of a touch joins it, and nothing is left down after it", arguments: [TouchPhase.down, .move, .up])
    func gestureKeepsItsFinger(_ phase: TouchPhase) async throws {
        // Given
        let wire = Wire()
        let gate = Gate()
        let sut = HeldInput { event, drain in
            await gate.pass()
            try await wire.send(event, drain)
        }
        let gesture = Task { try await sut.gesture(.tapAt(x: 1, y: 2), by: .longPress) }
        
        await gate.waitForArrival()
        
        // When
        let refusal = await #expect(throws: DigitError.self) { try await sut.touch(TouchOperator(phase, at: start)) }
        
        await gate.open()
        try await gesture.value
        try await sut.release()
        
        // Then
        #expect(refusal?.refusesArgument == true)
        #expect(await wire.sent == [.tapAt(x: 1, y: 2)])
    }
    
    @Test("of two that need the finger or one key at once, the second is refused before the first is sent")
    func secondAtOnceIsRefused() async throws {
        // Given
        let wire = Wire()
        let gate = Gate(holding: 2)
        let sut = HeldInput(prepare: { await gate.pass() }, send: { event, drain in try await wire.send(event, drain) })
        let touching = Task { try await sut.touch(TouchOperator(.down, at: start)) }
        let pressing = Task { try await sut.press(.key(4), .down) }
        
        await gate.waitForArrival()
        
        // When / Then
        await #expect(throws: DigitError.self) { try await sut.touch(TouchOperator(.down, at: end)) }
        await #expect(throws: DigitError.self) { try await sut.touch(TouchOperator(.move, at: end)) }
        await #expect(throws: DigitError.self) { try await sut.gesture(.tapAt(x: 1, y: 2), by: .tap) }
        await #expect(throws: DigitError.self) { try await sut.press(.key(4), .down) }
        await #expect(throws: DigitError.self) { try await sut.press(.key(4), .up) }
        await #expect(throws: DigitError.self) { try await sut.press([.key(4)]) }
        await #expect(throws: DigitError.self) { try await sut.refuseTyping() }
        #expect(await wire.sent.isEmpty)
        
        await gate.open()
        try await touching.value
        try await pressing.value
        #expect(await wire.sent.count == 2)
    }
    
    @Test("what could not be prepared is free for the next")
    func failedPreparationFreesWhatItTook() async throws {
        // Given
        let wire = Wire()
        let isRefusing = OSAllocatedUnfairLock(initialState: true)
        let sut = HeldInput(
            prepare: { if isRefusing.withLock({ isRefusing in isRefusing }) { throw Refused() } },
            send: { event, drain in try await wire.send(event, drain) }
        )
        
        await #expect(throws: Refused.self) { try await sut.touch(TouchOperator(.down, at: start)) }
        await #expect(throws: Refused.self) { try await sut.gesture(.tapAt(x: 1, y: 2), by: .tap) }
        await #expect(throws: Refused.self) { try await sut.press(.key(4), .down) }
        await #expect(throws: Refused.self) { try await sut.press([.key(4)]) }
        
        // When
        isRefusing.withLock { isRefusing in isRefusing = false }
        
        // Then
        try await sut.press([.key(4)])
        try await sut.touch(TouchOperator(.down, at: start))
    }
    
    // MARK: - Public
    // MARK: - Private
}
