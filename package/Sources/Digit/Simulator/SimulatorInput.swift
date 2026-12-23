//
//  SimulatorInput.swift
//  Digit
//
//  Created by JSilver on 8/16/26.
//

import FBSimulatorControl
import Foundation

struct SimulatorInput {
    // MARK: - Property
    private static let swipeDelta: Double = 10
    private static let dragDelta: Double = 1
    private static let dragHold: TimeInterval = 0.2
    
    var implementations: [Implementation] {
        var implementations: [Implementation] = [
            .perform(tap),
            .perform(longPress),
            .perform(swipe),
            .perform(drag),
            .perform(twoFingerDrag),
            .perform(touch),
            .perform(typeText),
            .perform(pressKey),
            .perform(key),
            .perform(releaseInput),
            .perform(pressButton),
            .perform(longPressButton),
            .perform(button),
            .perform(moveSlider)
        ]
        
        if let biometric = applePrivate.biometric {
            implementations.append(.perform(respondBiometric(biometric)))
        }
        
        return implementations
    }
    
    private let simulator: Simulator
    private let applePrivate: ApplePrivate
    private let held: HeldInput
    
    // MARK: - Initializer
    init(simulator: Simulator) {
        self.simulator = simulator
        self.applePrivate = ApplePrivate(simulator: simulator)
        self.held = HeldInput { event, drain in
            try await simulator.hid.connect().send(event: event, logger: simulator.logger, drain: drain)
        }
    }
    
    // MARK: - Public
    // MARK: - Private
    private func tap(_ operation: TapOperator) async throws {
        try await held.gesture(.tapAt(x: operation.point.x, y: operation.point.y), by: .tap)
    }
    
    private func longPress(_ operation: LongPressOperator) async throws {
        try await held.gesture(
            .tapAt(x: operation.point.x, y: operation.point.y, duration: operation.duration),
            by: .longPress
        )
    }
    
    private func swipe(_ operation: SwipeOperator) async throws {
        let edge = SimulatorHIDEdge(try await edge(near: operation.stroke.start))
        
        try await held.gesture(.swipe(operation.stroke, delta: Self.swipeDelta, edge: edge), by: .swipe)
    }
    
    private func drag(_ operation: DragOperator) async throws {
        let edge = SimulatorHIDEdge(try await edge(near: operation.stroke.start))
        
        try await held.gesture(
            .drag(operation.stroke, delta: Self.dragDelta, hold: Self.dragHold, edge: edge),
            by: .drag
        )
    }
    
    private func twoFingerDrag(_ operation: TwoFingerDragOperator) async throws {
        try await held.gesture(
            .twoFingerDrag(
                operation.first,
                operation.second,
                duration: operation.duration,
                delta: Self.dragDelta,
                hold: Self.dragHold
            ),
            by: .twoFingerDrag
        )
    }
    
    private func touch(_ operation: TouchOperator) async throws {
        let edge = operation.phase == .down && operation.secondPoint == nil ? try await edge(near: operation.point) : nil
        
        try await held.touch(operation, from: edge)
    }
    
    private func typeText(_ operation: TypeTextOperator) async throws {
        try await held.refuseTyping()
        
        try await SoftwareKeyboard(simulator: simulator, held: held).type(operation.text)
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
    
    // The thumb is where it is, whatever edge it is near.
    private func moveSlider(_ operation: MoveSliderOperator) async throws {
        guard let stroke = try operation.travel() else { return }
        
        try await held.gesture(.swipe(stroke, delta: Self.dragDelta), by: .moveSlider)
    }
    
    private func respondBiometric(
        _ biometric: Biometric
    ) -> (RespondBiometricOperator) async throws -> Void {
        { [applePrivate] operation in
            try applePrivate.respond(to: biometric, with: operation.outcome)
        }
    }
    
    private func edge(near point: Point) async throws -> ScreenEdge? {
        let size = try await simulator.displays.configuration().activeGeometry().pointSize
        
        return try Screen(width: size.width, height: size.height).edge(near: point)
    }
}
