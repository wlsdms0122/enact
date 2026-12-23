//
//  TwoFingerDragOperator.swift
//  Digit
//
//  Created by JSilver on 12/23/26.
//

import Foundation

// Two fingers that go down together, each move along a path of its own over one
// duration, and lift together at rest. One of the two may stay where it is.
public struct TwoFingerDragOperator: Operator {
    // MARK: - Property
    public static let operation = Operation.twoFingerDrag
    
    public let first: FingerPath
    public let second: FingerPath
    public let duration: TimeInterval
    
    // MARK: - Initializer
    public init(_ first: FingerPath, _ second: FingerPath, duration: TimeInterval) throws {
        guard duration > 0 else {
            throw DigitError.notPositive(field: "duration", value: duration)
        }
        
        guard first.start != first.end || second.start != second.end else {
            throw DigitError.nothingToDo(field: "distance between the ends")
        }
        
        guard first.start != second.start, first.end != second.end else {
            throw DigitError.nothingToDo(field: "distance between the fingers")
        }
        
        self.first = first
        self.second = second
        self.duration = duration
    }
    
    // MARK: - Public
    // MARK: - Private
}
