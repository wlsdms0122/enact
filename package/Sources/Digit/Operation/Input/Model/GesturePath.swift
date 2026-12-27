//
//  GesturePath.swift
//  Digit
//
//  Created by JSilver on 12/26/26.
//

import Foundation

/// Where what is held down goes: from the point it goes down at, through each step in order.
public struct GesturePath: Sendable, Equatable {
    // MARK: - Property
    public let start: Point
    public let steps: [GestureStep]
    
    // MARK: - Initializer
    public init(from start: Point, steps: [GestureStep]) throws {
        guard !steps.isEmpty else { throw DigitError.tooFew(field: "steps", count: 0, least: 1) }
        
        for step in steps { _ = try InputDuration(step.duration) }
        
        self.start = start
        self.steps = steps
        
        let length = legs.reduce(0) { total, leg in total + leg.length }
        
        guard length <= FingerPath.longest else {
            throw DigitError.outOfInterval(field: "length of the way", value: length, allowed: 0...FingerPath.longest)
        }
        
        _ = try InputDuration(steps.reduce(0) { total, step in total + step.duration })
    }
    
    // MARK: - Public
    // MARK: - Private
}
