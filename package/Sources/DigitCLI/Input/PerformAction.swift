//
//  PerformAction.swift
//  DigitCLI
//
//  Created by JSilver on 12/25/26.
//

import ArgumentParser
import Digit
import Foundation

struct PerformAction: DeviceCommand {
    // MARK: - Property
    static let configuration = CommandConfiguration(
        commandName: Operation.performAction.rawValue,
        abstract: "Have an element of a window of a Mac do an accessibility action.",
        discussion: """
            The action is one describe-ui gives among the element's actions, \
            such as press. It reaches a minimized window too.
            """
    )
    
    @OptionGroup var target: DeviceOption
    @Option(help: "number of the window") var window: Int
    @Option(parsing: .unconditional, help: "x,y in the window of the element") var point: Point
    @Argument(help: "action of the element") var action: String
    
    // MARK: - Initializer
    // MARK: - Public
    func perform(on device: Device) async throws -> Empty {
        try await device.run(PerformActionOperator(window: window, at: point, action: action))
        
        return Empty()
    }
    
    // MARK: - Private
}
