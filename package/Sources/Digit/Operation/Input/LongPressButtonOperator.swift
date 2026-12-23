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
        self.button = button
        self.duration = try InputDuration(duration).seconds
    }
    
    // MARK: - Public
    // MARK: - Private
}
