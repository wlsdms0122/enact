//
//  ActivateApp.swift
//  DigitCLI
//
//  Created by JSilver on 12/23/26.
//

import ArgumentParser
import Digit
import Foundation

package struct ActivateApp: DeviceCommand {
    // MARK: - Property
    package static let configuration = CommandConfiguration(
        commandName: Operation.activateApp.rawValue,
        abstract: "Bring an app to the front as it is.",
        discussion: """
            A running app keeps its state, where launch-app starts it anew. One \
            that is not running is launched. Prints the pid of the process.
            """
    )
    
    @OptionGroup package var target: DeviceOption
    @Option(name: .customLong("bundle-id"), help: "bundle identifier") package var bundleID: String
    
    // MARK: - Initializer
    package init() {}
    
    // MARK: - Public
    package func perform(on device: Device) async throws -> Int32 {
        try await device.run(ActivateAppOperator(bundleID: bundleID))
    }
    
    package func show(_ answer: Int32) { print(answer) }
    
    // MARK: - Private
}
