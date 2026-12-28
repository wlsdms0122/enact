//
//  EnactCLITests.swift
//  EnactCLITests
//
//  Created by JSilver on 10/31/26.
//

import ArgumentParser
import Digit
@testable import EnactCLI
import Foundation
import Testing

@Suite("The root holds the scenario commands and the device's")
struct EnactCLITests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("run, eval, draft, check, graph, library and device are the commands there are")
    func theRootsCommands() {
        // Given
        // When
        let sut = Set(EnactCLI.configuration.subcommands.compactMap { command in command.configuration.commandName })
        
        // Then
        #expect(sut == ["run", "eval", "draft", "check", "graph", "library", "device"])
    }
    
    @Test("a process ends with 64 for a refused argument alone, and with 1 for whatever else a command fails with", arguments: [
        (DigitError.noSuchKey(name: "hyper", reason: "none"), 64),
        (DigitError.notPositive(field: "duration", value: 0), 64),
        (ValidationError("--stop-at and --stop-before: give one stop"), 64),
        (ExitCode(1), 1),
        (DigitError.targetNotFound(udid: "x"), 1),
        (DigitError.deviceBusy(udid: "x"), 1),
        (DigitError.recordingFailed(reason: "the device ended it"), 1),
        (DigitError.commandFailed(command: "tap", message: "none"), 1),
        (DigitError.interrupted, 1),
        (CancellationError(), 1)
    ] as [(any Error, Int32)])
    func onlyARefusedArgumentExitsAsUsage(_ error: any Error, _ expected: Int32) {
        // Given
        // When
        let sut = EnactCLI.refusal(in: error) ?? error
        
        // Then
        #expect(EnactCLI.exitCode(for: sut).rawValue == expected)
    }
    
    // MARK: - Public
    // MARK: - Private
}
