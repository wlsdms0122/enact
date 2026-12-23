//
//  HoldButton.swift
//  DigitCLI
//
//  Created by JSilver on 12/23/26.
//

import ArgumentParser
import Digit
import Foundation

package struct HoldButton: DeviceCommand {
    // MARK: - Property
    package static let configuration = CommandConfiguration(
        commandName: Operation.button.rawValue,
        abstract: "Hold a hardware button down, or let it go.",
        discussion: """
            For a session, which keeps the button down from one line to the \
            next. A button already down is refused another down, and one that \
            is not down an up. A button still down when the session ends, or \
            when this command run on its own ends, is let go.
            """
    )
    
    @OptionGroup package var target: DeviceOption
    @Option(help: "down or up") package var phase: PressPhase
    @Argument(help: "home, lock, side, siri or apple-pay") package var button: Button
    
    // MARK: - Initializer
    package init() {}
    
    // MARK: - Public
    package func perform(on device: Device) async throws -> Empty {
        try await device.run(ButtonOperator(phase, button))
        
        return Empty()
    }
    
    // MARK: - Private
}
