//
//  BundleIdentifier.swift
//  Digit
//
//  Created by JSilver on 12/24/26.
//

import Foundation

/// The name of an application, which is some text.
struct BundleIdentifier {
    // MARK: - Property
    let text: String
    
    // MARK: - Initializer
    init(_ text: String) throws {
        guard !text.isEmpty else { throw DigitError.nothingToDo(field: "bundle id") }
        
        self.text = text
    }
    
    // MARK: - Public
    // MARK: - Private
}
