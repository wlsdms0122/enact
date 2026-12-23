//
//  LiveRecordingTests.swift
//  DigitCLITests
//
//  Created by JSilver on 12/24/26.
//

import Foundation
import Synchronization
import Testing
@testable import Digit
@testable import DigitCLI

@Suite("A command keeps a recording until it is stopped or the device ends it", .timeLimit(.minutes(1)))
struct LiveRecordingTests {
    // MARK: - Property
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
    
    @Test("one that is stopped ends well")
    func aStoppedRecordingEndsWell() async {
        // Given
        let loss = RecordingLoss()
        let sut = LiveRecording(lost: { await loss.reason() }, stop: { loss.end() })
        
        // When / Then
        await #expect(throws: Never.self) { try await sut.keep {} }
    }
    
    // MARK: - Private
}
