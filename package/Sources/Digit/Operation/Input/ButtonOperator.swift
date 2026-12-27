//
//  ButtonOperator.swift
//  Digit
//
//  Created by JSilver on 12/23/26.
//

import Foundation

/// One phase of a hardware button.
public struct ButtonOperator: Operator {
    // MARK: - Property
    public static let operation = Operation.button
    
    public let phase: PressPhase
    public let button: Button
    
    // MARK: - Initializer
    public init(_ phase: PressPhase, _ button: Button) {
        self.phase = phase
        self.button = button
    }
    
    // MARK: - Public
    // MARK: - Private
}
