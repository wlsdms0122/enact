//
//  ClickOperator.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

public struct ClickOperator: Operator {
    // MARK: - Property
    public static let operation = Operation.click
    
    private static let counts = 1...3
    
    public let window: Int
    public let point: Point
    public let button: PointerButton
    public let count: Int
    public let modifiers: [Modifier]
    
    // MARK: - Initializer
    public init(
        window: Int,
        at point: Point,
        button: PointerButton = .left,
        count: Int = 1,
        modifiers: [Modifier] = []
    ) throws {
        guard Self.counts.contains(count) else {
            throw DigitError.outOfRange(field: "count", value: count, allowed: Self.counts)
        }
        
        self.window = window
        self.point = point
        self.button = button
        self.count = count
        self.modifiers = modifiers
    }
    
    // MARK: - Public
    // MARK: - Private
}
