//
//  Recording.swift
//  Digit
//
//  Created by JSilver on 8/16/26.
//

import Foundation

struct Recording: @unchecked Sendable {
    // MARK: - Property
    private let loss: @Sendable () async -> DigitError?
    private let end: @Sendable () async throws -> Void
    
    // MARK: - Initializer
    init(
        loss: @escaping @Sendable () async -> DigitError? = { nil },
        end: @escaping @Sendable () async throws -> Void
    ) {
        self.loss = loss
        self.end = end
    }
    
    // MARK: - Public
    /// Waits for the recording to end: why it was lost where the device ended it,
    /// nil once it is stopped.
    func lost() async -> DigitError? {
        await loss()
    }
    
    func stop() async throws {
        try await end()
    }
    
    // MARK: - Private
}
