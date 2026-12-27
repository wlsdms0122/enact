//
//  LiveRecording.swift
//  DigitCLI
//
//  Created by JSilver on 12/24/26.
//

import Digit
import Foundation

/// A recording a command keeps until it is stopped. One the device ended, and one whose
/// output is lost, fail the command. However it ends, the device is stopped first and the
/// output closed last, once nothing writes to it or asks after it.
package struct LiveRecording: Sendable {
    // MARK: - Property
    private let lost: @Sendable () async -> DigitError?
    private let stop: @Sendable () async throws -> Void
    private let output: OutputFile?
    
    // MARK: - Initializer
    init(
        lost: @escaping @Sendable () async -> DigitError?,
        stop: @escaping @Sendable () async throws -> Void,
        to output: OutputFile?
    ) {
        self.lost = lost
        self.stop = stop
        self.output = output
    }
    
    package init(lost: @escaping @Sendable () async -> DigitError?, stop: @escaping @Sendable () async throws -> Void) {
        self.init(lost: lost, stop: stop, to: nil)
    }
    
    // MARK: - Public
    /// Keeps it until `stopped` returns, which a cancelled task has it do.
    package func keep(until stopped: @escaping @Sendable () async -> Void) async throws {
        let stopping = Task {
            await stopped()
            
            let isCutShort = Task.isCancelled
            
            // A task of its own, as the device is still to be waited for once this one is
            // cancelled.
            try await Task { try await stop() }.value
            
            return isCutShort
        }
        // One whose output is lost, and one the device ended, are stopped without waiting for
        // a signal.
        let watching = Task {
            if let output, await output.lost() { stopping.cancel() }
        }
        
        let lost = await self.lost()
        
        if lost != nil { stopping.cancel() }
        
        let stopped = await stopping.result
        
        watching.cancel()
        await watching.value
        
        let closed = stopped.flatMap { isCutShort in
            Result {
                try output?.close()
                
                return isCutShort
            }
        }
        
        if let lost { throw lost }
        
        guard try !closed.get() else { throw DigitError.recordingFailed(reason: "whoever reads what it writes is gone") }
    }
    
    // MARK: - Private
}
