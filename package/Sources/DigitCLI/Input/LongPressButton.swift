//
//  LongPressButton.swift
//  DigitCLI
//
//  Created by JSilver on 12/23/26.
//

import ArgumentParser
import Digit
import Foundation

package struct LongPressButton: DeviceCommand {
    // MARK: - Property
    package static let configuration = CommandConfiguration(
        commandName: Operation.longPressButton.rawValue,
        abstract: "Hold a hardware button down for a time."
    )
    
    @OptionGroup package var target: DeviceOption
    @Argument(help: "home, lock, side, siri or apple-pay") package var button: Button
    @Option(help: "seconds it is held") package var duration: Double = 1
    
    // MARK: - Initializer
    package init() {}
    
    // MARK: - Public
    package func perform(on device: Device) async throws -> Empty {
        try await device.run(try LongPressButtonOperator(button, duration: duration))
        
        return Empty()
    }
    
    // MARK: - Private
}
