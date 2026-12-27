//
//  LiveRecordingTests.swift
//  DigitCLITests
//
//  Created by JSilver on 12/24/26.
//

@testable import Digit
@testable import DigitCLI
import Foundation
import Synchronization
import Testing

@Suite(
    "A command keeps a recording until it is stopped, the device ends it, a write fails or nobody reads it",
    .timeLimit(.minutes(1))
)
struct LiveRecordingTests {
    // MARK: - Property
    private let file = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
        .appendingPathComponent("digit-recording-test-\(UUID().uuidString)")
    
    // MARK: - Initializer
    // MARK: - Test
    @Test("one the device ended is stopped without a signal, and fails")
    func aLostRecordingFails() async {
        // Given
        let stops = Mutex(0)
        let sut = LiveRecording(
            lost: { .recordingFailed(reason: "the device ended it") },
            stop: { stops.withLock { count in count += 1 } }
        )
        
        // When
        let error = await #expect(throws: DigitError.self) {
            try await sut.keep { while !Task.isCancelled { try? await Task.sleep(for: .milliseconds(10)) } }
        }
        
        // Then
        guard case .recordingFailed("the device ended it")? = error else {
            Issue.record("\(String(describing: error)) is not the device ending it")
            
            return
        }
        #expect(stops.withLock { count in count } == 1)
    }
    
    @Test("one whoever reads has left is stopped without a signal, in a task that is not cancelled, and fails")
    func anUnreadRecordingFails() async throws {
        // Given
        let output = Pipe()
        let loss = RecordingLoss()
        let stops = Mutex<[Bool]>([])
        let sut = LiveRecording(
            lost: { await loss.reason() },
            stop: {
                stops.withLock { stops in stops.append(Task.isCancelled) }
                loss.end()
            },
            to: OutputFile(path: nil, standardOutput: output.fileHandleForWriting)
        )
        
        try output.fileHandleForReading.close()
        
        // When
        let error = await #expect(throws: DigitError.self) {
            try await sut.keep { while !Task.isCancelled { try? await Task.sleep(for: .milliseconds(10)) } }
        }
        
        // Then
        #expect(error?.refusesArgument == false)
        #expect(stops.withLock { stops in stops } == [false])
    }
    
    @Test("one a write failed in is stopped without a signal, in a task that is not cancelled, and fails with the write")
    func anUnwrittenRecordingFails() async {
        // Given
        let output = OutputFile(path: file.path + "/none/new")
        let loss = RecordingLoss()
        let stops = Mutex<[Bool]>([])
        let sut = LiveRecording(
            lost: { await loss.reason() },
            stop: {
                stops.withLock { stops in stops.append(Task.isCancelled) }
                loss.end()
            },
            to: output
        )
        
        output.write(Data("a frame".utf8))
        
        // When
        let error = await #expect(throws: DigitError.self) {
            try await sut.keep { while !Task.isCancelled { try? await Task.sleep(for: .milliseconds(10)) } }
        }
        
        // Then
        #expect(error.map(String.init(describing:))?.contains("writing \(file.path)/none/new") == true)
        #expect(stops.withLock { stops in stops } == [false])
    }
    
    @Test("what the device gives while it stops is still written")
    func theOutputIsClosedAfterTheDeviceStops() async throws {
        defer { try? FileManager.default.removeItem(at: file) }
        
        // Given
        let output = OutputFile(path: file.path)
        let loss = RecordingLoss()
        let sut = LiveRecording(
            lost: { await loss.reason() },
            stop: {
                output.write(Data("the last".utf8))
                loss.end()
            },
            to: output
        )
        
        // When
        try await sut.keep {}
        
        // Then
        #expect(try String(contentsOf: file, encoding: .utf8) == "the last")
    }
    
    @Test("one a write fails in while it stops fails")
    func aWriteFailingInTheStopFails() async {
        // Given
        let output = OutputFile(path: file.path + "/none/new")
        let loss = RecordingLoss()
        let sut = LiveRecording(
            lost: { await loss.reason() },
            stop: {
                output.write(Data("the last".utf8))
                loss.end()
            },
            to: output
        )
        
        // When / Then
        await #expect(throws: DigitError.self) { try await sut.keep {} }
    }
    
    @Test("one that was told to stop before whoever reads it left ends well")
    func aReaderLeavingAfterTheStopIsNoFailure() async {
        // Given
        let output = Pipe()
        let reading = output.fileHandleForReading
        let loss = RecordingLoss()
        let sut = LiveRecording(
            lost: { await loss.reason() },
            stop: {
                try reading.close()
                // Longer than the reader is left unasked about.
                try await Task.sleep(for: .milliseconds(500))
                loss.end()
            },
            to: OutputFile(path: nil, standardOutput: output.fileHandleForWriting)
        )
        
        // When / Then
        await #expect(throws: Never.self) { try await sut.keep {} }
    }
    
    @Test("one that is stopped ends well")
    func aStoppedRecordingEndsWell() async {
        // Given
        let loss = RecordingLoss()
        let sut = LiveRecording(lost: { await loss.reason() }, stop: { loss.end() })
        
        // When / Then
        await #expect(throws: Never.self) { try await sut.keep {} }
    }
    
    @Test("one whose reader has stopped reading and not gone ends once the device gives up on it", .timeLimit(.minutes(1)))
    func endsThoughAWriteIsBlocked() async throws {
        // Given
        let pipe = Pipe()
        let output = OutputFile(path: nil, standardOutput: pipe.fileHandleForWriting)
        let (writes, writing) = AsyncStream<Void>.makeStream()
        Thread.detachNewThread {
            writing.finish()
            // More than a pipe holds.
            output.write(Data(count: 1 << 20))
        }
        for await _ in writes {}
        let sut = LiveRecording(
            lost: { nil },
            stop: { throw DigitError.recordingFailed(reason: "whoever reads it did not take all of it") },
            to: output
        )
        
        // When / Then
        await #expect(throws: DigitError.self) { try await sut.keep {} }
        
        // Lets the write go.
        try pipe.fileHandleForReading.close()
    }
    
    // MARK: - Public
    // MARK: - Private
}
