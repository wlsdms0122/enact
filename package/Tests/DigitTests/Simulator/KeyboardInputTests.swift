//
//  KeyboardInputTests.swift
//  DigitTests
//
//  Created by JSilver on 12/23/26.
//

@testable import Digit
import FBSimulatorControl
import Foundation
import os
import Testing

@Suite("Keys are pressed on the keyboard their connection connected")
struct KeyboardInputTests {
    private struct Refused: Error {}
    
    /// A device, and all it was sent.
    private final class Desk: Sendable {
        struct State {
            var takesKeyboard = true
            var refusesKeyboard = false
            var refusesReports = false
            var keyboards: [Keyboard] = []
            var events: [SimulatorHIDEvent] = []
        }
        
        // MARK: - Property
        let state = OSAllocatedUnfairLock(initialState: State())
        
        var reports: [[Set<UInt32>]] { state.withLock { state in state.keyboards.map(\.reports) } }
        var attached: [Bool] { state.withLock { state in state.keyboards.map(\.isAttached) } }
        var events: [SimulatorHIDEvent] { state.withLock { state in state.events } }
        
        // MARK: - Initializer
        // MARK: - Public
        /// Where it has a gate, a keyboard is attached once the gate is open.
        func keyboard(after gate: Gate? = nil) -> KeyboardInput {
            KeyboardInput(
                attach: {
                    await gate?.pass()
                    
                    return try self.state.withLock { state in
                        if state.refusesKeyboard { throw Refused() }
                        
                        guard state.takesKeyboard else { return nil }
                        
                        let keyboard = Keyboard { self.state.withLock { state in state.refusesReports } }
                        
                        state.keyboards.append(keyboard)
                        
                        return keyboard
                    }
                },
                deliver: { event, _ in self.state.withLock { state in state.events.append(event) } }
            )
        }
        
        func change(_ change: @Sendable (inout State) -> Void) {
            state.withLock { state in change(&state) }
        }
        
        // MARK: - Private
    }
    
    private final class Keyboard: AttachedKeyboard {
        // MARK: - Property
        var isAttached: Bool { state.withLock { state in state.isAttached } }
        var reports: [Set<UInt32>] { state.withLock { state in state.reports } }
        
        private let refuses: @Sendable () -> Bool
        private let state = OSAllocatedUnfairLock(initialState: (isAttached: true, reports: [Set<UInt32>]()))
        
        // MARK: - Initializer
        init(refuses: @escaping @Sendable () -> Bool) {
            self.refuses = refuses
        }
        
        // MARK: - Public
        func send(_ report: KeyboardReport) async throws {
            if refuses() { throw Refused() }
            
            state.withLock { state in state.reports.append(report.keys) }
        }
        
        func detach() {
            state.withLock { state in state.isAttached = false }
        }
        
        // MARK: - Private
    }
    
    // MARK: - Property
    private let point = Point(x: 200, y: 600)
    
    // MARK: - Initializer
    // MARK: - Test
    @Test("where it is connected, keys go down and up on one keyboard, each report with all that are down")
    func connectedKeysShareAKeyboard() async throws {
        // Given
        let desk = Desk()
        let sut = desk.keyboard()
        let held = HeldInput(prepare: sut.prepare, send: sut.send)
        
        try await sut.set(.connected) { _ in }
        
        // When
        try await held.press([.key(227), .key(225), .key(4)])
        
        // Then
        #expect(desk.reports == [[[227], [227, 225], [227, 225, 4], [227, 225], [227], []]])
        #expect(desk.events.isEmpty)
    }
    
    @Test("where it is not connected, or the device takes no keyboard, a key is sent with none", arguments: [true, false])
    func keyIsSentWithNoKeyboard(_ isConnected: Bool) async throws {
        // Given
        let desk = Desk()
        let sut = desk.keyboard()
        let held = HeldInput(prepare: sut.prepare, send: sut.send)
        
        if isConnected {
            desk.change { state in state.takesKeyboard = false }
            try await sut.set(.connected) { _ in }
        }
        
        // When
        try await held.press([.key(4)])
        
        // Then
        #expect(desk.reports.isEmpty)
        #expect(desk.events == [.keyboard(direction: .down, keyCode: 4), .keyboard(direction: .up, keyCode: 4)])
    }
    
    @Test("it is attached before the first thing put down after it is connected, and detached once it is disconnected")
    func keyboardIsAttachedWhileConnected() async throws {
        // Given
        let desk = Desk()
        let sut = desk.keyboard()
        let held = HeldInput(prepare: sut.prepare, send: sut.send)
        
        try await held.touch(TouchOperator(.down, at: point))
        try await sut.set(.connected) { _ in }
        
        // When
        try await held.touch(TouchOperator(.up, at: point))
        
        let lifted = desk.attached
        
        try await held.gesture(.tapAt(x: 1, y: 2), by: .tap)
        try await held.press([.button(.home)])
        
        let tapped = desk.attached
        
        try await sut.set(.disconnected) { _ in }
        try await held.press(.key(5), .down)
        
        // Then
        #expect(lifted == [])
        #expect(tapped == [true])
        #expect(desk.attached == [false])
        #expect(desk.events.last == .keyboard(direction: .down, keyCode: 5))
    }
    
    @Test("where it cannot be attached nothing is put down, and what is down can be let go of")
    func refusedKeyboardPutsNothingDown() async throws {
        // Given
        let desk = Desk()
        let sut = desk.keyboard()
        let held = HeldInput(prepare: sut.prepare, send: sut.send)
        
        try await held.press(.button(.side), .down)
        try await sut.set(.connected) { _ in }
        desk.change { state in state.refusesKeyboard = true }
        
        // When / Then
        await #expect(throws: Refused.self) { try await held.touch(TouchOperator(.down, at: point)) }
        await #expect(throws: Refused.self) { try await held.gesture(.tapAt(x: 1, y: 2), by: .tap) }
        await #expect(throws: Refused.self) { try await held.press([.key(4)]) }
        try await held.release()
        #expect(desk.events == [
            .button(direction: .down, button: .sideButton),
            .button(direction: .up, button: .sideButton)
        ])
        desk.change { state in state.refusesKeyboard = false }
        try await held.touch(TouchOperator(.down, at: point))
    }
    
    @Test("a keyboard the device dropped is made again with the keys still held, before the next goes down")
    func droppedKeyboardIsMadeAgain() async throws {
        // Given
        let desk = Desk()
        let sut = desk.keyboard()
        let held = HeldInput(prepare: sut.prepare, send: sut.send)
        
        try await sut.set(.connected) { _ in }
        try await held.press(.key(225), .down)
        try await held.press(.key(4), .down)
        desk.state.withLock { state in state.keyboards[0].detach() }
        
        // When
        try await held.press(.key(4), .up)
        try await held.press([.key(5)])
        try await held.press(.key(225), .up)
        
        // Then
        #expect(desk.reports.last == [[225], [225, 5], [225], []])
        #expect(desk.events.isEmpty)
    }
    
    @Test("a down that failed is no longer down, and an up that failed went with the keyboard")
    func failedReportDetaches() async throws {
        // Given
        let desk = Desk()
        let sut = desk.keyboard()
        let held = HeldInput(prepare: sut.prepare, send: sut.send)
        
        try await sut.set(.connected) { _ in }
        try await held.press(.key(5), .down)
        desk.change { state in state.refusesReports = true }
        
        // When
        await #expect(throws: Refused.self) { try await held.press(.key(4), .down) }
        try await held.press(.key(5), .up)
        desk.change { state in state.refusesReports = false }
        try await held.press([.key(4)])
        
        // Then
        #expect(desk.reports == [[[5]], [[4], []]])
        #expect(desk.attached == [false, true])
        #expect(desk.events.isEmpty)
    }
    
    @Test("letting go of the keys leaves the touch and the button down")
    func keysAreReleasedAlone() async throws {
        // Given
        let desk = Desk()
        let sut = desk.keyboard()
        let held = HeldInput(prepare: sut.prepare, send: sut.send)
        
        try await sut.set(.connected) { _ in }
        try await held.press(.key(225), .down)
        try await held.press(.button(.side), .down)
        try await held.touch(TouchOperator(.down, at: point))
        
        // When
        try await held.releaseKeys()
        
        // Then
        #expect(desk.reports == [[[225], []]])
        #expect(desk.events.count == 2)
        try await held.press(.key(225), .down)
        await #expect(throws: DigitError.self) { try await held.press(.button(.side), .down) }
    }
    
    @Test("it settles at once where nothing was pressed, and half a second after a key", arguments: [true, false])
    func settlesAfterAKey(_ isConnected: Bool) async throws {
        // Given
        let sut = Desk().keyboard()
        let clock = ContinuousClock()
        
        if isConnected { try await sut.set(.connected) { _ in } }
        
        try await sut.prepare()
        
        if isConnected { try await sut.settle() }
        
        // When
        let untouched = try await clock.measure { try await sut.settle() }
        
        try await sut.send(.keyboard(direction: .down, keyCode: 4), .onClose)
        
        let pressed = try await clock.measure { try await sut.settle() }
        
        // Then
        #expect(untouched < .milliseconds(400))
        #expect(pressed > .milliseconds(400))
    }
    
    @Test("the keyboard is attached before a language is told")
    func settlesOnAnAttachedKeyboard() async throws {
        // Given
        let desk = Desk()
        let sut = desk.keyboard()
        
        try await sut.set(.connected) { _ in }
        
        // When
        try await sut.settle()
        
        // Then
        #expect(desk.attached == [true])
    }
    
    @Test("a key that is to have been seen by its answer is given time")
    func drainedKeyIsGivenTime() async throws {
        // Given
        let sut = Desk().keyboard()
        
        try await sut.set(.connected) { _ in }
        try await sut.prepare()
        
        // When
        let taken = try await ContinuousClock().measure {
            try await sut.send(.keyboard(direction: .down, keyCode: 4), .perEvent)
        }
        
        // Then
        #expect(taken >= .milliseconds(80))
    }
    
    @Test("connected again it is the same keyboard, and so it is where the device refused to be told", arguments: [HardwareKeyboard.connected, .disconnected])
    func keyboardOutlastsWhatDoesNotDisconnectIt(_ told: HardwareKeyboard) async throws {
        // Given
        let desk = Desk()
        let sut = desk.keyboard()
        let held = HeldInput(prepare: sut.prepare, send: sut.send)
        
        try await sut.set(.connected) { _ in }
        try await held.press([.key(4)])
        
        // When
        if told == .connected {
            try await sut.set(told) { _ in }
        } else {
            await #expect(throws: Refused.self) { try await sut.set(told) { _ in throw Refused() } }
        }
        
        try await held.press([.key(5)])
        
        // Then
        #expect(desk.attached == [true])
        #expect(desk.reports == [[[4], [], [5], []]])
    }
    
    @Test("what needs it while it is attached waits for the one keyboard")
    func attachmentIsShared() async throws {
        // Given
        let desk = Desk()
        let gate = Gate()
        let sut = desk.keyboard(after: gate)
        
        try await sut.set(.connected) { _ in }
        
        // When
        let pressing = Task { try await sut.prepare() }
        
        await gate.waitForArrival()
        
        let settling = Task { try await sut.settle() }
        
        // Long enough for a second attachment to come to the gate.
        try await Task.sleep(for: .milliseconds(50))
        await gate.open()
        try await pressing.value
        try await settling.value
        
        // Then
        #expect(desk.attached == [true])
    }
    
    @Test("disconnected while it is attached, it does not stay")
    func disconnectedWhileAttachedDetaches() async throws {
        // Given
        let desk = Desk()
        let gate = Gate()
        let sut = desk.keyboard(after: gate)
        
        try await sut.set(.connected) { _ in }
        
        let preparing = Task { try await sut.prepare() }
        
        await gate.waitForArrival()
        
        // When
        try await sut.set(.disconnected) { _ in }
        await gate.open()
        try await preparing.value
        
        // Then
        #expect(desk.attached == [false])
    }
    
    // MARK: - Public
    // MARK: - Private
}
