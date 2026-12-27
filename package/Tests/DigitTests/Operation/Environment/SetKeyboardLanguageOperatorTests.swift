//
//  SetKeyboardLanguageOperatorTests.swift
//  DigitTests
//
//  Created by JSilver on 12/23/26.
//

@testable import Digit
import Testing

@Suite("The hardware keyboard has a language")
struct SetKeyboardLanguageOperatorTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("an empty language is refused as an argument")
    func emptyLanguageIsRefused() throws {
        // Given
        // When
        let error = try #require(throws: DigitError.self) { try SetKeyboardLanguageOperator("") }
        
        // Then
        #expect(error.refusesArgument)
    }
    
    // MARK: - Public
    // MARK: - Private
}
