//
//  SetKeyboardLanguageOperatorTests.swift
//  DigitTests
//
//  Created by JSilver on 12/23/26.
//

import Testing
@testable import Digit

@Suite("The hardware keyboard has a language")
struct SetKeyboardLanguageOperatorTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("an empty language is refused as an argument")
    func emptyLanguageIsRefused() throws {
        // When
        let error = try #require(throws: DigitError.self) { try SetKeyboardLanguageOperator("") }
        
        // Then
        #expect(error.refusesArgument)
    }
}
