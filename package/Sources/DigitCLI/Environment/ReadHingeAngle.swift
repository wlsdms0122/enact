//
//  ReadHingeAngle.swift
//  DigitCLI
//
//  Created by JSilver on 12/24/26.
//

import ArgumentParser
import Digit
import Foundation

struct ReadHingeAngle: DeviceCommand {
    // MARK: - Property
    static let configuration = CommandConfiguration(
        commandName: Operation.hingeAngle.rawValue,
        abstract: "Print the angle of the hinge in degrees, 0 closed and 180 flat.",
        discussion: """
            It is the last one the device told of. One that has turned to an \
            angle in between can stay a few degrees short of it.
            """
    )
    
    @OptionGroup var target: DeviceOption
    
    // MARK: - Initializer
    // MARK: - Public
    func perform(on device: Device) async throws -> HingeAngle {
        try await device.run(HingeAngleOperator())
    }
    
    func show(_ answer: HingeAngle) { print(answer.degrees) }
    
    // MARK: - Private
}
