//
//  SetHingeAngle.swift
//  DigitCLI
//
//  Created by JSilver on 12/24/26.
//

import ArgumentParser
import Digit
import Foundation

package struct SetHingeAngle: DeviceCommand {
    // MARK: - Property
    package static let configuration = CommandConfiguration(
        commandName: Operation.setHingeAngle.rawValue,
        abstract: "Move the hinge of a device that folds to an angle.",
        discussion: """
            Returns once the device has taken the angle, while it still turns \
            to it, and waits for no screen. set-hinge folds or unfolds the \
            device and waits for the screen.
            """
    )
    
    @OptionGroup package var target: DeviceOption
    @Argument(help: "0…180 degrees, closed to flat") package var degrees: Double
    
    // MARK: - Initializer
    package init() {}
    
    // MARK: - Public
    package func perform(on device: Device) async throws -> Empty {
        try await device.run(SetHingeAngleOperator(degrees: degrees))
        
        return Empty()
    }
    
    // MARK: - Private
}
