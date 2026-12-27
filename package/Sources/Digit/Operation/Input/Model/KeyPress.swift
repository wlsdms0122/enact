//
//  KeyPress.swift
//  Digit
//
//  Created by JSilver on 8/16/26.
//

import Foundation

/// One key of the keyboard and whether it takes shift. `KeyboardLayout` gives it by the
/// key's name or the character it types.
public struct KeyPress: Sendable, Equatable {
    // MARK: - Property
    let code: UInt32
    public let shifted: Bool
    
    private static let held: ClosedRange<UInt32> = 224...231
    
    // MARK: - Initializer
    init?(code: UInt32, shifted: Bool = false) {
        guard !Self.held.contains(code) else { return nil }
        
        self.code = code
        self.shifted = shifted
    }
    
    // MARK: - Public
    // MARK: - Private
}
