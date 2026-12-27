//
//  ExitCodeTests.swift
//  DigitCLITests
//
//  Created by JSilver on 12/24/26.
//

import ArgumentParser
@testable import Digit
@testable import DigitCLI
import Testing

@Suite("A command that was refused what it was given exits as one that does not read")
struct ExitCodeTests {
    /// A device that does nothing, for what is refused before it.
    private final class IdleBackend: DeviceBackend {
        // MARK: - Property
        let info = DeviceInfo(udid: "STUB", name: "stub", osVersion: "iOS 27.0", state: .booted)
        
        var dispatchTable: DispatchTable { DispatchTable([]) }
        
        // MARK: - Initializer
        // MARK: - Public
        func supports(_: Digit.Operation) async throws -> Bool { false }
        
        // MARK: - Private
    }
    
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("a refused argument exits 64, and what the device refused, or a stop, exits 1", arguments: [
        (DigitError.noSuchKey(name: "hyper", reason: "none"), 64),
        (DigitError.outOfPhase(reason: "a touch is already down"), 64),
        (DigitError.noSoftwareKeyboard, 1),
        (DigitError.interrupted, 1)
    ] as [(DigitError, Int32)])
    func refusalExitsAsUsage(_ error: DigitError, _ expected: Int32) {
        // Given
        // When
        let sut = PressKey.exitCode(for: ValidationError(refusing: error) ?? error)
        
        // Then
        #expect(sut.rawValue == expected)
    }
    
    @Test("a key no keyboard has is refused alike by a press and by a phase")
    func unknownKeyIsRefusedAlike() async throws {
        // Given
        let device = Device(backend: IdleBackend())
        let press = try PressKey.parse(["--udid", "STUB", "--key", "hyper"])
        let phase = try Key.parse(["--udid", "STUB", "--phase", "down", "--key", "hyper"])
        
        // When
        let refusals = [
            await #expect(throws: DigitError.self) { _ = try await press.perform(on: device) },
            await #expect(throws: DigitError.self) { _ = try await phase.perform(on: device) }
        ]
        
        // Then
        #expect(refusals.allSatisfy { refusal in refusal?.refusesArgument == true })
    }
    
    // MARK: - Public
    // MARK: - Private
}
