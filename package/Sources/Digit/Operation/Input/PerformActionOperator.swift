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
    /// Refused where none of the actions an element offers is of its name, or where more than
    /// one is, as nothing says which of them is meant.
    func refuseUnfit(among names: [String]) throws {
        let count = names.count { name in name == action }
        
        guard count > 0 else {
            throw DigitError.actionFailed(action, reason: "no element at the point offers it")
        }
        
        guard count == 1 else {
            throw DigitError.actionFailed(
                action,
                reason: "the application gives the element \(count) actions of that name"
            )
        }
    }
    
    // MARK: - Private
}
