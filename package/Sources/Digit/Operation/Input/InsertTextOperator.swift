//
//  InsertTextOperator.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

public struct InsertTextOperator: Operator {
    // MARK: - Property
    public static let operation = Operation.insertText
    
    public let window: Int
    public let text: String
    
    // MARK: - Initializer
    public init(window: Int, _ text: String) throws {
        guard !text.isEmpty else { throw DigitError.nothingToDo(field: "text") }
        
        self.window = window
        self.text = text
    }
    
    // MARK: - Public
    // MARK: - Private
}
