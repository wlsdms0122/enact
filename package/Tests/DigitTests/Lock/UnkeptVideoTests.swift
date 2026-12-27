//
//  UnkeptVideoTests.swift
//  DigitTests
//
//  Created by JSilver on 12/24/26.
//

@testable import Digit
import Foundation
import Testing

@Suite("A video that ended without its file is lost, and closed")
struct UnkeptVideoTests {
    private final class UnkeptBackend: DeviceBackend {
        // MARK: - Property
        let info = DeviceInfo(udid: "udid-unkept", name: "stub", osVersion: "iOS 27.0", state: .booted)
        
        var dispatchTable: DispatchTable {
            DispatchTable([
                .perform({ (_: RecordVideoOperator) in
                    Recording { throw UnkeptRecording(reason: .recordingFailed(reason: "the disk is full")) }
                })
            ])
        }
        
        // MARK: - Initializer
        // MARK: - Public
        func supports(_: Digit.Operation) async throws -> Bool { true }
        
        // MARK: - Private
    }
    
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("it is told as lost, and the next video starts")
    func theNextVideoStarts() async throws {
        // Given
        let directory = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
            .appendingPathComponent("digit-unkept-test-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        
        let sut = Device(backend: UnkeptBackend(), lock: DeviceLock(directory: directory))
        
        // When
        let first = try await sut.recordVideo(to: "/tmp/one.mp4") { "done" }
        let second = try await sut.recordVideo(to: "/tmp/two.mp4") { "done" }
        
        // Then
        for recorded in [first, second] {
            guard case .recordingFailed("the disk is full")? = recorded.lost else {
                Issue.record("\(String(describing: recorded.lost)) is not why the file was not kept")
                
                continue
            }
            
            #expect(try recorded.outcome.get() == "done")
        }
    }
    
    // MARK: - Public
    // MARK: - Private
}
