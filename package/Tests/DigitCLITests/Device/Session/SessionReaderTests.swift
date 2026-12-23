//
//  SessionReaderTests.swift
//  DigitCLITests
//
//  Created by JSilver on 12/23/26.
//

import Foundation
import Testing
@testable import Digit
@testable import DigitCLI

@Suite("A session lets go of what its lines left down, however it ends", .serialized)
struct SessionReaderTests {
    private struct Unanswered: Error {}
    
    // Counts the releases a device is asked for.
    private final class ReleaseBackend: DeviceBackend, @unchecked Sendable {
        // MARK: - Property
        let info = DeviceInfo(udid: "STUB", name: "stub", osVersion: "iOS 27.0", state: .booted)
        
        var dispatchTable: DispatchTable {
            DispatchTable([.perform(release)])
        }
        
        private(set) var releases = 0
        
        // MARK: - Initializer
        // MARK: - Public
        func supports(_: Digit.Operation) async throws -> Bool { true }
        
        // MARK: - Private
        private func release(_: ReleaseInputOperator) { releases += 1 }
    }
    
    // MARK: - Property
    private let sut = SessionReader()
    
    // MARK: - Initializer
    // MARK: - Test
    @Test("the end of its input ends it")
    func endOfInputReleases() async throws {
        // Given
        let backend = ReleaseBackend()
        let pipe = Pipe()
        pipe.fileHandleForWriting.write(Data("a\nb\n".utf8))
        try pipe.fileHandleForWriting.close()
        
        nonisolated(unsafe) var lines: [String] = []
        
        // When
        try await sut.forEachLine(of: pipe.fileHandleForReading, on: Device(backend: backend)) { line in
            lines.append(String(decoding: line, as: UTF8.self))
        }
        
        // Then
        #expect(lines == ["a", "b"])
        #expect(backend.releases == 1)
    }
    
    @Test("a line that cannot be answered ends it, and the failure is told")
    func unansweredLineReleases() async throws {
        // Given
        let backend = ReleaseBackend()
        let pipe = Pipe()
        pipe.fileHandleForWriting.write(Data("a\n".utf8))
        
        // When / Then
        await #expect(throws: Unanswered.self) {
            try await sut.forEachLine(of: pipe.fileHandleForReading, on: Device(backend: backend)) { _ in throw Unanswered() }
        }
        #expect(backend.releases == 1)
        
        try pipe.fileHandleForWriting.close()
    }
    
    @Test("a termination signal ends it while its input is still open, and the lines after the one in hand are not done")
    func signalReleases() async throws {
        // Given
        let backend = ReleaseBackend()
        let pipe = Pipe()
        pipe.fileHandleForWriting.write(Data("a\nb\nc\n".utf8))
        
        nonisolated(unsafe) var lines: [String] = []
        
        // When
        try await sut.forEachLine(of: pipe.fileHandleForReading, on: Device(backend: backend)) { line in
            lines.append(String(decoding: line, as: UTF8.self))
            kill(getpid(), SIGTERM)
            // Ended by the cancellation the signal brings.
            try? await Task.sleep(for: .seconds(60))
        }
        
        // Then
        #expect(lines == ["a"])
        #expect(backend.releases == 1)
        
        try pipe.fileHandleForWriting.close()
    }
    
    // MARK: - Private
}
