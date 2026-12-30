//
//  SimulatorInput.swift
//  Digit
//
//  Created by JSilver on 8/16/26.
//

import CoreSimulator
import FBSimulatorAX
import FBSimulatorControl
import Foundation

struct SimulatorInput {
    // MARK: - Property
    /// An application takes a language half a second after the device is told it, and
    /// nothing tells that it has.
    private static let languageDelay: Duration = .milliseconds(800)
    
    var implementations: [Implementation] {
        var implementations: [Implementation] = [
            .perform(tap),
            .perform(longPress),
            .perform(swipe),
            .perform(drag),
            .perform(twoFingerDrag),
            .perform(gesture),
            .perform(touch),
            .perform(typeText),
            .perform(pressKey),
            .perform(key),
            .perform(releaseInput),
            .perform(pressButton),
            .perform(longPressButton),
            .perform(button),
            .perform(moveSlider),
            .perform(performAction),
            .perform(setHardwareKeyboard),
            .perform(setKeyboardLanguage)
        ]
        
        if let biometric = applePrivate.biometric {
            implementations.append(.perform(respondBiometric(biometric)))
        }
        
        return implementations
    }
    
    private let simulator: Simulator
    private let applePrivate: ApplePrivate
    private let keyboard: KeyboardInput
    private let held: HeldInput
    
    // MARK: - Initializer
    init(simulator: Simulator) {
        let keyboard = KeyboardInput(
            attach: { try await SimulatorKeyboard.attached(to: simulator) },
            deliver: { event, drain in
                let hid = try await simulator.hid.connect()
                
                guard drain == .perEvent else {
                    return try await hid.send(event: event, logger: simulator.logger, drain: drain)
                }
                
                try await hid.send(events: PacedEvent(event), logger: simulator.logger)
            }
        )
        
        self.simulator = simulator
        self.applePrivate = ApplePrivate(simulator: simulator)
        self.keyboard = keyboard
        self.held = HeldInput(prepare: keyboard.prepare, send: keyboard.send)
    }
    
    // MARK: - Public
    // MARK: - Private
    private func tap(_ operation: TapOperator) async throws {
        try await held.gesture(.gesture(operation, on: screen()), by: .tap)
    }
    
    private func longPress(_ operation: LongPressOperator) async throws {
        try await held.gesture(.gesture(operation, on: screen()), by: .longPress)
    }
    
    private func swipe(_ operation: SwipeOperator) async throws {
        try await held.gesture(.gesture(operation, on: screen()), by: .swipe)
    }
    
    private func drag(_ operation: DragOperator) async throws {
        try await held.gesture(.gesture(operation, on: screen()), by: .drag)
    }
    
    private func twoFingerDrag(_ operation: TwoFingerDragOperator) async throws {
        try await held.gesture(.gesture(operation), by: .twoFingerDrag)
    }
    
    private func gesture(_ operation: GestureOperator) async throws {
        try await held.gesture(.gesture(operation, on: screen()), by: .gesture)
    }
    
    /// A move and an up follow a finger, so they wait for no read of the screen.
    private func touch(_ operation: TouchOperator) async throws {
        let edge = try await operation.phase == .down ? operation.edge(on: screen()) : nil
        
        try await held.touch(operation, from: edge)
    }
    
    private func typeText(_ operation: TypeTextOperator) async throws {
        try await held.refuseTyping()
        
        let reader = AccessibilityReader(simulator: simulator)
        let frames = try await SpringBoard(simulator: simulator).frames()
        let keyboard = SoftwareKeyboard(
            read: {
                TypingScreen(try await reader.read(.frontmost).map { element in
                    Element(element, springBoardFrames: frames)
                })
            },
            tap: { [held] point in try await held.gesture(.tapAt(x: point.x, y: point.y), by: .typeText) },
            press: { [held] code in try await held.press([.key(code)]) }
        )
        
        try await keyboard.type(operation.text)
    }
    
    private func pressKey(_ operation: PressKeyOperator) async throws {
        let shift = operation.press.shifted ? [Modifier.shift.code] : []
        
        try await held.press(
            (operation.modifiers.map(\.code) + shift + [operation.press.code]).map(HardwareControl.key)
        )
    }
    
    private func key(_ operation: KeyOperator) async throws {
        try await held.press(.key(operation.code), operation.phase)
    }
    
    private func releaseInput(_: ReleaseInputOperator) async throws {
        try await held.release()
    }
    
    private func pressButton(_ operation: PressButtonOperator) async throws {
        try await held.press([.button(operation.button)])
    }
    
    private func longPressButton(_ operation: LongPressButtonOperator) async throws {
        try await held.press([.button(operation.button)], for: .seconds(operation.duration))
    }
    
    private func button(_ operation: ButtonOperator) async throws {
        try await held.press(.button(operation.button), operation.phase)
    }
    
    private func moveSlider(_ operation: MoveSliderOperator) async throws {
        guard let event = try SimulatorHIDEvent.gesture(operation) else { return }
        
        try await held.gesture(event, by: .moveSlider)
    }
    
    /// The read wakes an application whose accessibility sleeps, which would answer that it
    /// offers nothing.
    private func performAction(_ operation: PerformActionOperator) async throws {
        let query: AccessibilityElementQuery = try .element(at: operation.point, on: try await screen())
        let elements = try await AccessibilityReader(simulator: simulator).read(query)
        
        try operation.refuseUnfit(among: elements.flatMap { element in (element.customActions ?? nil) ?? [] })
        
        do {
            try await simulator.uiAutomation(backend: .accessibility)
                .performCustomAction(named: operation.action, on: query)
        } catch AccessibilityError.customActionFailed {
            // idb says the same of an application that did not answer in time.
            throw DigitError.actionFailed(
                operation.action,
                reason: "the application answered that it did not do it, or did not answer and may have done it"
            )
        } catch AccessibilityError.serviceNotAnswering {
            throw DigitError.actionFailed(operation.action, reason: "the application did not answer, and may have done it")
        }
    }
    
    /// The keys that are down are down on the keyboard this changes.
    private func setHardwareKeyboard(_ operation: SetHardwareKeyboardOperator) async throws {
        try await held.releaseKeys()
        
        try await keyboard.set(operation.keyboard) { [simulator] keyboard in
            try simulator.device.setHardwareKeyboardEnabled(keyboard == .connected, keyboardType: 0)
        }
    }
    
    private func setKeyboardLanguage(_ operation: SetKeyboardLanguageOperator) async throws {
        try await keyboard.settle()
        
        do {
            // CoreSimulator takes `zh_Hans` and refuses `zh-Hans`.
            try simulator.device.setKeyboardLanguage(Locale.identifier(.icu, from: operation.language))
        } catch {
            throw DigitError.commandFailed(
                command: SetKeyboardLanguageOperator.operation.rawValue,
                message: "the device did not take '\(operation.language)' (\(error.localizedDescription))"
            )
        }
        
        try await Task.sleep(for: Self.languageDelay)
    }
    
    private func respondBiometric(
        _ biometric: Biometric
    ) -> (RespondBiometricOperator) async throws -> Void {
        { [applePrivate] operation in
            try applePrivate.respond(to: biometric, with: operation.outcome)
        }
    }
    
    private func screen() async throws -> Screen {
        try await Screen(of: simulator)
    }
}
