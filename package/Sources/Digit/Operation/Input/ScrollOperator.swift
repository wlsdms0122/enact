//
//  ScrollOperator.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

public struct ScrollOperator: Operator {
    // MARK: - Property
    public static let operation = Operation.scroll
    
    private static let reach = -10_000...10_000
    
    public let window: Int
    public let point: Point
    // In points. A positive one asks for what is to the right of what is shown, or below it.
    public let dx: Int
    public let dy: Int
    public let modifiers: [Modifier]
    
    // MARK: - Initializer
    public init(window: Int, at point: Point, dx: Int, dy: Int, modifiers: [Modifier] = []) throws {
        for (field, value) in [("dx", dx), ("dy", dy)] where !Self.reach.contains(value) {
            throw DigitError.outOfRange(field: field, value: value, allowed: Self.reach)
        }
        
        guard dx != 0 || dy != 0 else { throw DigitError.nothingToDo(field: "distance to scroll") }
        
        self.window = window
        self.point = point
        self.dx = dx
        self.dy = dy
        self.modifiers = modifiers
    }
    
    // MARK: - Public
    // MARK: - Private
}
