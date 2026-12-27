//
//  ListPermissions.swift
//  DigitCLI
//
//  Created by JSilver on 12/27/26.
//

import ArgumentParser
import Digit
import Foundation

struct ListPermissions: DeviceCommand {
    // MARK: - Property
    static let configuration = CommandConfiguration(
        commandName: "permissions",
        abstract: "What this device allows enact, and what it does not.",
        discussion: """
            control is to read the screen and give it input, and capture is to \
            take pictures and videos of it. A simulator always allows \
            both. A Mac allows what the person at it has turned on for enact, \
            and refuses an operation that needs more. This asks the person for \
            nothing; request-permission does. What the device allows an app on \
            it is set-privacy's.
            """
    )
    static let looksAtPermissions = true
    
    @OptionGroup var target: DeviceOption
    @OptionGroup var output: OutputOption
    
    // MARK: - Initializer
    // MARK: - Public
    func perform(on device: Device) async throws -> [PermissionState] { device.permissions }
    
    func show(_ answer: [PermissionState]) throws {
        try output.emit(answer) {
            TerminalTable().render(
                answer.map { state in [state.permission.rawValue, state.isGranted ? "granted" : "not-granted"] }
            )
        }
    }
    
    // MARK: - Private
}
