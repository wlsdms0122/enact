//
//  GestureStep.swift
//  Digit
//
//  Created by JSilver on 12/24/26.
//

import Foundation

/// What a finger that is down does next, or a pointer whose button is: it moves in a
/// straight line to a point, or rests where it is, over a duration.
public enum GestureStep: Sendable, Equatable {
    case move(to: Point, duration: TimeInterval)
    case rest(duration: TimeInterval)
    
    // MARK: - Property
    /// How long a finger rests to have come to rest, so what it lets go of stays there.
    public static let settlingDuration: TimeInterval = 0.2
    
    public var duration: TimeInterval {
        switch self {
        case let .move(_, duration), let .rest(duration):
            duration
        }
    }
    
    // MARK: - Initializer
    // MARK: - Public
    // MARK: - Private
}
