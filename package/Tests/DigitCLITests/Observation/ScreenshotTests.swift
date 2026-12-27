//
//  ScreenshotTests.swift
//  DigitCLITests
//
//  Created by JSilver on 12/24/26.
//

@testable import Digit
@testable import DigitCLI
import Foundation
import Testing

@Suite("A screenshot is written to a file")
struct ScreenshotTests {
    /// Shows one picture, or fails to where it is given why.
    private final class ScreenBackend: DeviceBackend, @unchecked Sendable {
        // MARK: - Property
        let info = DeviceInfo(udid: "STUB", name: "stub", osVersion: "iOS 27.0", state: .booted)
        
        var dispatchTable: DispatchTable { DispatchTable([.perform(shoot)]) }
        
        private(set) var shots = 0
        
        private let failure: DigitError?
        
        // MARK: - Initializer
        init(failure: DigitError? = nil) {
            self.failure = failure
        }
        
        // MARK: - Public
        func supports(_: Digit.Operation) async throws -> Bool { true }
        
        // MARK: - Private
        private func shoot(_: ScreenshotOperator) throws -> Data {
            shots += 1
            
            if let failure { throw failure }
            
            return Data("picture".utf8)
        }
    }
    
    // MARK: - Property
    private let file = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
        .appendingPathComponent("digit-screenshot-test-\(UUID().uuidString).png")
    
    // MARK: - Initializer
    // MARK: - Test
    @Test("a file that is there is written over")
    func aFileIsWrittenOver() async throws {
        defer { try? FileManager.default.removeItem(at: file) }
        
        // Given
        try Data("a longer older picture".utf8).write(to: file)
        
        let sut = try Screenshot.parse(["--udid", "STUB", "--output", file.path])
        
        // When
        _ = try await sut.perform(on: Device(backend: ScreenBackend()))
        
        // Then
        #expect(try String(contentsOf: file, encoding: .utf8) == "picture")
    }
    
    @Test("a folder, and a file in a folder that is not there, exit 64 before the device is asked", arguments: ["", "none/new.png"])
    func aFolderIsRefused(_ name: String) async throws {
        // Given
        let backend = ScreenBackend()
        let sut = try Screenshot.parse(["--udid", "STUB", "--output", NSTemporaryDirectory() + name])
        
        // When
        let error = await #expect(throws: (any Error).self) { _ = try await sut.perform(on: Device(backend: backend)) }
        
        // Then
        #expect(Screenshot.exitCode(for: try #require(error)).rawValue == 64)
        #expect(backend.shots == 0)
    }
    
    @Test("one the device does not give makes no file")
    func aFailedOneMakesNoFile() async throws {
        // Given
        let sut = try Screenshot.parse(["--udid", "STUB", "--output", file.path])
        
        // When / Then
        await #expect(throws: DigitError.self) {
            _ = try await sut.perform(on: Device(backend: ScreenBackend(failure: .interrupted)))
        }
        #expect(!FileManager.default.fileExists(atPath: file.path))
    }
    
    // MARK: - Public
    // MARK: - Private
}
