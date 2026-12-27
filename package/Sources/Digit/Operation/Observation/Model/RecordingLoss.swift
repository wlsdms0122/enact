//
//  RecordingLoss.swift
//  Digit
//
//  Created by JSilver on 12/24/26.
//

import Foundation

/// Why a recording was lost while it ran. It is settled once: by the first reason told, or
/// as none when the recording is stopped before any is.
struct RecordingLoss: Sendable {
    // MARK: - Property
    private let telling: AsyncStream<DigitError>.Continuation
    private let told: Task<DigitError?, Never>
    
    // MARK: - Initializer
    init() {
        let (reasons, telling) = AsyncStream<DigitError>.makeStream()
        
        self.telling = telling
        self.told = Task { await reasons.first { _ in true } }
    }
    
    // MARK: - Public
    /// Waits until it is settled.
    func reason() async -> DigitError? {
        await told.value
    }
    
    func lose(_ reason: DigitError) {
        telling.yield(reason)
        telling.finish()
    }
    
    func end() {
        telling.finish()
    }
    
    // MARK: - Private
}
