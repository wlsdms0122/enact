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
    public let stroke: Stroke
    public let button: PointerButton
    public let modifiers: [Modifier]
    
    // MARK: - Initializer
    public init(
        window: Int,
        _ stroke: Stroke,
        button: PointerButton = .left,
        modifiers: [Modifier] = []
    ) {
        self.window = window
        self.stroke = stroke
        self.button = button
        self.modifiers = modifiers
    }
    
    // MARK: - Public
    // MARK: - Private
}
