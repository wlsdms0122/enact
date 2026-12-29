//
//  PerformActionOperator.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

public struct PerformActionOperator: WindowedOperator {
    // MARK: - Property
    public static let operation = Operation.performAction
    
    public let window: Int?
    public let point: Point
    /// One of the `actions` of an element.
    public let action: String
    
    // MARK: - Initializer
    public init(window: Int? = nil, at point: Point, action: String) throws {
        guard !action.isEmpty else { throw DigitError.nothingToDo(field: "action") }
        
        self.window = window
        self.point = point
        self.action = action
    }
    
    // MARK: - Public
    // MARK: - Private
}
