//
//  TimeLimit.swift
//  Digit
//
//  Created by JSilver on 12/24/26.
//

import Foundation

/// Ends a wait once its time is up, for work that does not heed cancellation too. Such
/// work is cancelled and left behind, and what it still does comes after the failure.
struct TimeLimit {
    // MARK: - Property
    private let duration: Duration
    private let error: any Error
    
    // MARK: - Initializer
    init(_ duration: Duration, error: any Error) {
        self.duration = duration
        self.error = error
    }
    
    // MARK: - Public
    func wait<Value: Sendable>(
        for work: @escaping @Sendable () async throws -> Value
    ) async throws -> Value {
        let (outcomes, outcome) = AsyncThrowingStream<Value, any Error>.makeStream()
        
        let working = Task {
            do {
                outcome.yield(try await work())
                outcome.finish()
            } catch {
                outcome.finish(throwing: error)
            }
        }
        let expiring = Task {
            try await Task.sleep(for: duration)
            
            outcome.finish(throwing: error)
        }
        
        defer {
            working.cancel()
            expiring.cancel()
        }
        
        for try await value in outcomes { return value }
        
        throw CancellationError()
    }
    
    // MARK: - Private
}
