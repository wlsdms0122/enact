//
//  StreamVideoTests.swift
//  DigitCLITests
//
//  Created by JSilver on 12/24/26.
//

@testable import Digit
@testable import DigitCLI
import Foundation
import Testing

@Suite("A stream that is refused leaves its output as it was")
struct StreamVideoTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("a rate that is none is refused before the file is opened")
    func aRefusedRateKeepsTheFile() async throws {
        // Given
        let file = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
            .appendingPathComponent("digit-stream-test-\(UUID().uuidString).h264")
        defer { try? FileManager.default.removeItem(at: file) }
        
        try Data("kept".utf8).write(to: file)
        
        let sut = try StreamVideo.parse(["--udid", "NONE", "--fps", "0", "--output", file.path])
        
        // When
        await #expect(throws: (any Error).self) { try await sut.run() }
        
        // Then
        #expect(try String(contentsOf: file, encoding: .utf8) == "kept")
    }
    
    // MARK: - Public
    // MARK: - Private
}
