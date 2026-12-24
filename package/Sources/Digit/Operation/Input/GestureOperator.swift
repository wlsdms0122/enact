//
//  GestureOperator.swift
//  Digit
//
//  Created by JSilver on 12/24/26.
//

import Foundation

// Any whole movement of one finger. It goes down at a point, takes each step in order,
// and lifts right after the last.
public struct GestureOperator: Operator {
    // MARK: - Property
    public static let operation = Operation.gesture
    
    public let start: Point
    public let steps: [GestureStep]
    
    // MARK: - Initializer
    public init(from start: Point, steps: [GestureStep]) throws {
        guard !steps.isEmpty else { throw DigitError.tooFew(field: "steps", count: 0, least: 1) }
        
        for step in steps { _ = try InputDuration(step.duration) }
        
        self.start = start
        self.steps = steps
        
        let length = paths.reduce(0) { total, path in total + path.length }
        
        guard length <= FingerPath.longest else {
            throw DigitError.outOfInterval(field: "length of the way", value: length, allowed: 0...FingerPath.longest)
        }
        
        _ = try InputDuration(steps.reduce(0) { total, step in total + step.duration })
    }
    
    // MARK: - Public
    // MARK: - Private
}
