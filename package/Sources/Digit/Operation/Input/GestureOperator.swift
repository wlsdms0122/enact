//
//  GestureOperator.swift
//  Digit
//
//  Created by JSilver on 12/24/26.
//

import Foundation

/// Any whole movement of one finger. It goes down at a point, takes each step in order,
/// and lifts right after the last.
public struct GestureOperator: Operator {
    // MARK: - Property
    public static let operation = Operation.gesture
    
    public let path: GesturePath
    
    // MARK: - Initializer
    public init(from start: Point, steps: [GestureStep]) throws {
        path = try GesturePath(from: start, steps: steps)
    }
    
    // MARK: - Public
    // MARK: - Private
}
