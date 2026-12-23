//
//  LiveRecording.swift
//  DigitCLI
//
//  Created by JSilver on 12/24/26.
//

import Digit
import Foundation

// A recording a command keeps until it is stopped. One the device ended fails the command.
struct LiveRecording: Sendable {
    // MARK: - Property
    private let lost: @Sendable () async -> DigitError?
    private let stop: @Sendable () async throws -> Void
    
    // MARK: - Initializer
    init(lost: @escaping @Sendable () async -> DigitError?, stop: @escaping @Sendable () async throws -> Void) {
        self.lost = lost
        self.stop = stop
    }
    
    // MARK: - Public
    // Keeps it until `stopped` returns, which a cancelled task has it do.
    func keep(until stopped: @escaping @Sendable () async -> Void) async throws {
        let stopping = Task {
            await stopped()
            try await stop()
        }
        let lost = await self.lost()
        
        // A recording the device ended is stopped without waiting for a signal.
        if lost != nil { stopping.cancel() }
        
        let end = await stopping.result
        
        if let lost { throw lost }
        
        try end.get()
    }
    
    // MARK: - Private
}
