//
//  RecordingLossTests.swift
//  DigitTests
//
//  Created by JSilver on 12/24/26.
//

@testable import Digit
import Foundation
import Testing

@Suite("A recording the device ends is lost", .timeLimit(.minutes(1)))
struct RecordingLossTests {
    private final class EndingBackend: DeviceBackend, Sendable {
        // MARK: - Property
        let info = DeviceInfo(udid: "udid-ending", name: "stub", osVersion: "iOS 27.0", state: .booted)
        let loss = RecordingLoss()
        
        var dispatchTable: DispatchTable {
            DispatchTable([
                .perform({ (_: RecordVideoOperator) in self.recording() }),
                .perform({ (_: RecordLogOperator) in self.recording() })
            ])
        }
        
        // MARK: - Initializer
        // MARK: - Public
        func supports(_: Digit.Operation) async throws -> Bool { true }
        
        // MARK: - Private
        private func recording() -> Recording {
            Recording(loss: { [loss] in await loss.reason() }, end: { [loss] in loss.end() })
        }
    }
    
    // MARK: - Property
    private let directory = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
        .appendingPathComponent("digit-loss-test-\(UUID().uuidString)", isDirectory: true)
    
    // MARK: - Initializer
    // MARK: - Test
    @Test("a reason told is the one kept, and none is once it has ended")
    func theFirstReasonIsKept() async {
        // Given
        let lost = RecordingLoss()
        let stopped = RecordingLoss()
        
        // When
        lost.lose(.recordingFailed(reason: "first"))
        lost.lose(.recordingFailed(reason: "second"))
        lost.end()
        stopped.end()
        stopped.lose(.recordingFailed(reason: "late"))
        
        // Then
        for _ in 1...2 {
            guard case .recordingFailed("first")? = await lost.reason() else {
                Issue.record("the first reason was not kept")
                
                return
            }
        }
        
        #expect(await stopped.reason() == nil)
    }
    
    @Test("work that only keeps the recording ends with it, and the recording is lost", arguments: [false, true])
    func theWorkEndsWithIt(_ isVideo: Bool) async throws {
        defer { try? FileManager.default.removeItem(at: directory) }
        
        // Given
        let backend = EndingBackend()
        let sut = Device(backend: backend, lock: DeviceLock(directory: directory))
        let keeping: @Sendable () async -> Void = {
            backend.loss.lose(.recordingFailed(reason: "the device ended it"))
            
            while !Task.isCancelled { try? await Task.sleep(for: .milliseconds(10)) }
        }
        
        // When
        let recorded =
            if isVideo {
                try await sut.recordVideo(to: "/tmp/one.mp4", stoppingWhenLost: true, while: keeping)
            } else {
                try await sut.recordLog(to: "/tmp/one.log", matching: nil, stoppingWhenLost: true, while: keeping)
            }
        
        // Then
        guard case .recordingFailed("the device ended it")? = recorded.lost else {
            Issue.record("\(String(describing: recorded.lost)) is not the device ending it")
            
            return
        }
    }
    
    @Test("any other work goes on to its own end, beside the lost recording")
    func otherWorkGoesOn() async throws {
        defer { try? FileManager.default.removeItem(at: directory) }
        
        // Given
        let backend = EndingBackend()
        let sut = Device(backend: backend, lock: DeviceLock(directory: directory))
        
        // When
        let recorded = try await sut.recordVideo(to: "/tmp/one.mp4") {
            backend.loss.lose(.recordingFailed(reason: "the device ended it"))
            try await Task.sleep(for: .milliseconds(50))
            
            return "done"
        }
        
        // Then
        #expect(try recorded.outcome.get() == "done")
        #expect(recorded.lost != nil)
    }
    
    @Test("a recording that is stopped is not lost")
    func aStoppedOneIsKept() async throws {
        defer { try? FileManager.default.removeItem(at: directory) }
        
        // Given
        let sut = Device(backend: EndingBackend(), lock: DeviceLock(directory: directory))
        
        // When
        let recorded = try await sut.recordVideo(to: "/tmp/one.mp4", stoppingWhenLost: true) { "done" }
        
        // Then
        #expect(try recorded.outcome.get() == "done")
        #expect(recorded.lost == nil)
    }
    
    // MARK: - Public
    // MARK: - Private
}
