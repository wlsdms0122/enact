//
//  PressKeyOperator.swift
//  Digit
//
//  Created by JSilver on 8/16/26.
//

import Foundation

public struct PressKeyOperator: WindowedOperator {
    // MARK: - Property
    public static let operation = Operation.pressKey
    
    public let window: Int?
    public let press: KeyPress
    public let modifiers: [Modifier]
    
    // MARK: - Initializer
    public init(window: Int? = nil, press: KeyPress, modifiers: [Modifier] = []) {
        self.window = window
        self.press = press
        self.modifiers = modifiers
    }
    
    /// The key by its name or the character it types.
    public init(window: Int? = nil, named name: String, modifiers: [Modifier] = []) throws {
        self.init(window: window, press: try KeyboardLayout().knownPress(named: name), modifiers: modifiers)
    }
    
    // MARK: - Public
    // MARK: - Private
}
