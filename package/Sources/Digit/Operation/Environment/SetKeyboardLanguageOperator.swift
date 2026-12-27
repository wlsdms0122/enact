//
//  SetKeyboardLanguageOperator.swift
//  Digit
//
//  Created by JSilver on 12/23/26.
//

import Foundation

public struct SetKeyboardLanguageOperator: Operator {
    // MARK: - Property
    public static let operation = Operation.setKeyboardLanguage
    
    /// A BCP 47 tag.
    public let language: String
    
    // MARK: - Initializer
    public init(_ language: String) throws {
        guard !language.isEmpty else { throw DigitError.nothingToDo(field: "language") }
        
        self.language = language
    }
    
    // MARK: - Public
    // MARK: - Private
}
