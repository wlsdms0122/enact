//
//  SessionReader.swift
//  DigitCLI
//
//  Created by JSilver on 12/23/26.
//

import Digit
import Foundation

// Hands a session's lines over one at a time until standard input ends, an
// interrupt or a termination signal arrives, or whoever reads the answers is
// gone, and lets go of what the lines left down on the device.
package struct SessionReader: Sendable {
    // MARK: - Property
    // MARK: - Initializer
    package init() {}
    
    // MARK: - Public
    package func forEachLine(
        of handle: FileHandle = .standardInput,
        answeringTo output: FileHandle = .standardOutput,
        on device: Device,
        _ body: @escaping @Sendable (Data) async throws -> Void
    ) async throws {
        let signals = SignalWaiter([SIGINT, SIGTERM])
        defer { signals.disarm() }
        
        try await device.releasingInput {
            let (lines, received) = AsyncThrowingStream<Data, any Error>.makeStream()
            
            // A read of standard input does not end when it is cancelled, so it is
            // left behind and only the lines it hands over are.
            Task {
                do {
                    try await StandardInput().forEachLine(of: handle) { line in received.yield(line) }
                    received.finish()
                } catch {
                    received.finish(throwing: error)
                }
            }
            
            let answering = Task {
                for try await line in lines {
                    // Lines read before the stop are still handed over after it.
                    guard !Task.isCancelled else { break }
                    
                    try await body(line)
                }
                
                return !Task.isCancelled
            }
            let leaving = Task {
                if await OutputReader(of: output).goes() { answering.cancel() }
            }
            let stopping = Task {
                await signals.wait()
                
                guard signals.hasArrived else { return }
                
                // The line in hand is waited for, and a second signal ends the
                // process where that line does not end.
                signals.disarm()
                answering.cancel()
            }
            defer {
                stopping.cancel()
                leaving.cancel()
            }
            
            guard try await answering.value || signals.hasArrived else {
                throw UnansweredLine(reason: "whoever reads the answers is gone")
            }
        }
    }
    
    // MARK: - Private
}
