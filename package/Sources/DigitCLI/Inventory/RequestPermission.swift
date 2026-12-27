//
//  RequestPermission.swift
//  DigitCLI
//
//  Created by JSilver on 12/27/26.
//

import ArgumentParser
import Digit
import Foundation

struct RequestPermission: DeviceCommand {
    // MARK: - Property
    static let configuration = CommandConfiguration(
        commandName: "request-permission",
        abstract: "Have the person at the device asked to allow enact control or capture.",
        discussion: """
            Without a name it asks for the first that enact does not have: turn \
            it on, and run this again for the next. It prints which it asked \
            for, and nothing where there is nothing to ask for. It does not wait \
            for the person; permissions tells what is on.
            """
    )
    static let looksAtPermissions = true
    
    @OptionGroup var target: DeviceOption
    @Argument(help: "control or capture") var permission: Permission?
    
    // MARK: - Initializer
    // MARK: - Public
    func perform(on device: Device) async throws -> Permission? {
        device.requestPermission(permission)
    }
    
    func show(_ answer: Permission?) {
        if let answer { print(answer.rawValue) }
    }
    
    // MARK: - Private
}
