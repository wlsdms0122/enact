//
//  KeyOperator.swift
//  Digit
//
//  Created by JSilver on 12/23/26.
//

import Foundation

// One phase of a hardware key, named as a press names it, a modifier and the
// keys on the right of the keyboard among them.
public struct KeyOperator: Operator {
    // MARK: - Property
    public static let operation = Operation.key
    
    public let phase: PressPhase
    public let code: UInt32
    
    // MARK: - Initializer
    public init(_ phase: PressPhase, named name: String) throws {
        self.phase = phase
        self.code = try KeyboardLayout().key(named: name)
    }
    
    // MARK: - Public
    // MARK: - Private
}
