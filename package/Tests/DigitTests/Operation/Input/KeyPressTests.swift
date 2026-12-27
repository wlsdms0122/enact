//
//  KeyPressTests.swift
//  DigitTests
//
//  Created by JSilver on 8/16/26.
//

@testable import Digit
import Testing

@Suite("A key press is never a modifier")
struct KeyPressTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("a modifier code is refused", arguments: UInt32(224)...UInt32(231))
    func noModifierCodeCanBecomeAPress(code: UInt32) {
        // Given
        // When / Then
        #expect(KeyPress(code: code) == nil)
    }
    
    @Test("the codes on either side of the modifier block press", arguments: [UInt32(223), 232])
    func theNeighboursPress(code: UInt32) {
        // Given
        // When / Then
        #expect(KeyPress(code: code) != nil)
    }
    
    @Test("a press is of the key its name says, and a name no key has is refused with the names there are")
    func aPressIsNamed() throws {
        // Given
        // When
        let sut = try PressKeyOperator(named: "Return", modifiers: [.command])
        let refusal = #expect(throws: DigitError.self) { try PressKeyOperator(named: "hyper") }
        
        // Then
        #expect(sut.press == KeyboardLayout().press(named: "return"))
        #expect(sut.modifiers == [.command])
        #expect(refusal?.refusesArgument == true)
        #expect(refusal?.description.contains("page-up") == true)
    }
    
    @Test("every modifier has a spelling of its own")
    func everyModifierIsSpelled() {
        // Given
        // When / Then
        for name in ["shift", "control", "option", "command"] {
            #expect(Modifier(rawValue: name) != nil)
        }
    }
    
    // MARK: - Public
    // MARK: - Private
}
