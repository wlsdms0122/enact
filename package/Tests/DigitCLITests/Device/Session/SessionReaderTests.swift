//
//  SessionReaderTests.swift
//  DigitCLITests
//
//  Created by JSilver on 12/23/26.
//

@testable import Digit
@testable import DigitCLI
import Foundation
import Testing

@Suite("A session lets go of what its lines left down, however it ends", .serialized)
struct SessionReaderTests {
    private struct Unanswered: Error {}
    
    /// Counts the releases a device is asked for.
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
    
    @Test("whoever reads the answers going ends it while its input is still open", .timeLimit(.minutes(1)))
    func goneReaderReleases() async throws {
        // Given
        let backend = ReleaseBackend()
        let pipe = Pipe()
        let answers = Pipe()
        let reading = answers.fileHandleForReading
        pipe.fileHandleForWriting.write(Data("a\n".utf8))
        
        // When / Then
        await #expect(throws: UnansweredLine.self) {
            try await sut.forEachLine(
                of: pipe.fileHandleForReading,
                answeringTo: answers.fileHandleForWriting,
                on: Device(backend: backend)
            ) { _ in
                try reading.close()
            }
        }
        #expect(backend.releases == 1)
        
        try pipe.fileHandleForWriting.close()
    }
    
    @Test("a caller on one socket that has sent its last line and still reads has every line answered")
    func halfClosedSocketIsStillRead() async throws {
        // Given
        let backend = ReleaseBackend()
        var ends: [Int32] = [0, 0]
        
        try #require(socketpair(AF_UNIX, SOCK_STREAM, 0, &ends) == 0)
        
        let session = FileHandle(fileDescriptor: ends[0], closeOnDealloc: true)
        let caller = FileHandle(fileDescriptor: ends[1], closeOnDealloc: true)
        
        try caller.write(contentsOf: Data("a\nb\n".utf8))
        shutdown(caller.fileDescriptor, SHUT_WR)
        
        // When
        try await sut.forEachLine(of: session, answeringTo: session, on: Device(backend: backend)) { line in
            // Longer than the reader is left unasked about.
            try await Task.sleep(for: .milliseconds(400))
            try session.write(contentsOf: line + Data("\n".utf8))
        }
        
        // Then
        #expect(String(decoding: caller.availableData, as: UTF8.self) == "a\nb\n")
        #expect(backend.releases == 1)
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
    
    // MARK: - Public
    // MARK: - Private
}
