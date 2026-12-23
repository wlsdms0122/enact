//
//  Capabilities.swift
//  DigitCLI
//
//  Created by JSilver on 8/16/26.
//

import ArgumentParser
import Digit
import Foundation

struct Capabilities: DeviceCommand {
    // MARK: - Property
    static let configuration = CommandConfiguration(
        commandName: "capabilities",
        abstract: "Operations this device supports.",
        discussion: """
            Whoever is to do many things to a device learns here, before the \
            first, whether it does them all.
            """
    )
    
    @OptionGroup var target: DeviceOption
    @OptionGroup var output: OutputOption
    
    // MARK: - Initializer
    // MARK: - Public
    func perform(on device: Device) async throws -> [String] {
        try await device.capabilities().map(\.rawValue).sorted()
    }
    
    func show(_ answer: [String]) throws {
        try output.emit(answer) { answer.joined(separator: "\n") }
    }
    
    // MARK: - Private
}
