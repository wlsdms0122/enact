//
//  FrameTests.swift
//  DigitCLITests
//
//  Created by JSilver on 8/16/26.
//

import Digit
@testable import DigitCLI
import Testing

@Suite("A frame argument is exactly four numbers")
struct FrameTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("four numbers are a frame")
    func fourNumbersAreAFrame() {
        // Given
        // When / Then
        #expect(Element.Frame(argument: "1,2,3,4") != nil)
    }
    
    @Test("an empty field is refused", arguments: [",1,2,3,4", "1,2,,3,4", "1,2,3,4,"])
    func anEmptyFieldIsRefused(argument: String) {
        // Given
        // When / Then
        #expect(Element.Frame(argument: argument) == nil)
    }
    
    // MARK: - Public
    // MARK: - Private
}
