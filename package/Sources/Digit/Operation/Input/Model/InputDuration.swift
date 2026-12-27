//
//  InputDuration.swift
//  Digit
//
//  Created by JSilver on 12/24/26.
//

import Foundation

/// How long an input lasts, in seconds: more than none, and a year at most.
struct InputDuration {
    // MARK: - Property
    static let longest: TimeInterval = 31_536_000
    
    let seconds: TimeInterval
    
    // MARK: - Initializer
    init(_ seconds: TimeInterval) throws {
        guard seconds > 0 else { throw DigitError.notPositive(field: "duration", value: seconds) }
        
        guard seconds <= Self.longest else {
            throw DigitError.outOfInterval(field: "duration", value: seconds, allowed: 0...Self.longest)
        }
        
        self.seconds = seconds
    }
    
    // MARK: - Public
    // MARK: - Private
}
