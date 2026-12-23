//
//  LongPressButtonOperator.swift
//  Digit
//
//  Created by JSilver on 12/23/26.
//

import Foundation

public struct LongPressButtonOperator: Operator {
    // MARK: - Property
    public static let operation = Operation.longPressButton
    
    public let button: Button
    public let duration: TimeInterval
    
    // MARK: - Initializer
    public init(_ button: Button, duration: TimeInterval) throws {
        guard duration > 0 else {
            throw DigitError.notPositive(field: "duration", value: duration)
        }
        
        self.button = button
        self.duration = duration
    }
    
    // MARK: - Public
    // MARK: - Private
}
