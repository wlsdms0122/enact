//
//  PerformAction.swift
//  DigitCLI
//
//  Created by JSilver on 12/25/26.
//

import ArgumentParser
import Digit
import Foundation

package struct PerformAction: DeviceCommand {
    // MARK: - Property
    package static let configuration = CommandConfiguration(
        commandName: Operation.performAction.rawValue,
        abstract: "Have an element do an accessibility action it offers.",
        discussion: """
            The action is one describe-ui gives among the element's actions, by \
            the name the application gives it, such as Archive. On a Mac an \
            element is in one window, which may be minimized, and offers what \
            macOS has for it too, such as press.
            """
    )
    
    @OptionGroup package var target: DeviceOption
    @Option(help: "number of the window, on a Mac") package var window: Int?
    @Option(parsing: .unconditional, help: "x,y of the element, on the screen or in the window") package var point: Point
    @Argument(help: "action of the element") package var action: String
    
    // MARK: - Initializer
    package init() {}
    
    // MARK: - Public
    package func perform(on device: Device) async throws -> Empty {
        try await device.run(PerformActionOperator(window: window, at: point, action: action))
        
        return Empty()
    }
    
    // MARK: - Private
}
