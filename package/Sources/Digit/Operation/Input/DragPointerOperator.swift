//
//  DragPointerOperator.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

public struct DragPointerOperator: Operator {
    // MARK: - Property
    public static let operation = Operation.dragPointer
    
    public let window: Int
    public let path: GesturePath
    public let button: PointerButton
    public let modifiers: [Modifier]
    
    // MARK: - Initializer
    public init(
        window: Int,
        from start: Point,
        steps: [GestureStep],
        button: PointerButton = .left,
        modifiers: [Modifier] = []
    ) throws {
        self.window = window
        self.path = try GesturePath(from: start, steps: steps)
        self.button = button
        self.modifiers = modifiers
    }
    
    // MARK: - Public
    // MARK: - Private
}
