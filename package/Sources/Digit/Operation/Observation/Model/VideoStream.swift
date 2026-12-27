//
//  VideoStream.swift
//  Digit
//
//  Created by JSilver on 11/10/26.
//

import Foundation

public struct VideoStream: Sendable {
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
    /// Waits for the stream to end: why it was lost where the device ended it, nil once
    /// it is stopped.
    public func lost() async -> DigitError? {
        await loss()
    }
    
    public func stop() async throws {
        try await end()
    }
    
    // MARK: - Private
}
