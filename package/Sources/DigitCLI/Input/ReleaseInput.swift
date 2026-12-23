//
//  ReleaseInput.swift
//  DigitCLI
//
//  Created by JSilver on 12/23/26.
//

import ArgumentParser
import Digit
import Foundation

package struct ReleaseInput: DeviceCommand {
    // MARK: - Property
    package static let configuration = CommandConfiguration(
        commandName: Operation.releaseInput.rawValue,
        abstract: "Let go of every finger, key and button a session has down.",
        discussion: """
            For a session whose caller lost track of what it holds, as a window \
            that never saw the mouse button come up. A session does the same \
            when it ends. With nothing down it does nothing.
            """
    )
    
    @OptionGroup package var target: DeviceOption
    
    // MARK: - Initializer
    package init() {}
    
    // MARK: - Public
    package func perform(on device: Device) async throws -> Empty {
        try await device.run(ReleaseInputOperator())
        
        return Empty()
    }
    
    // MARK: - Private
}
