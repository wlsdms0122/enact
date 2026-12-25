//
//  InsertText.swift
//  DigitCLI
//
//  Created by JSilver on 12/25/26.
//

import ArgumentParser
import Digit
import Foundation

struct InsertText: DeviceCommand {
    // MARK: - Property
    static let configuration = CommandConfiguration(
        commandName: Operation.insertText.rawValue,
        abstract: "Enter text into whatever has the keyboard in a window of a Mac.",
        discussion: """
            Each character is entered as it is written, whichever input source \
            the Mac is set to. A line break is a press of return, and a tab one \
            of tab.
            """
    )
    
    @OptionGroup var target: DeviceOption
    @Option(help: "number of the window") var window: Int
    @Argument(help: "text to enter") var text: String
    
    // MARK: - Initializer
    // MARK: - Public
    func perform(on device: Device) async throws -> Empty {
        try await device.run(InsertTextOperator(window: window, text))
        
        return Empty()
    }
    
    // MARK: - Private
}
