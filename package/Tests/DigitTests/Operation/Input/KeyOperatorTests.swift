//
//  KeyOperatorTests.swift
//  DigitTests
//
//  Created by JSilver on 12/23/26.
//

@testable import Digit
import Foundation
import Testing

@Suite("A key phase names one key")
struct KeyOperatorTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("a character, a named key, a modifier and a key on the right are each one key", arguments: [
        ("a", 4), ("caps-lock", 57), ("numpad-0", 98), ("numpad-enter", 88), ("lang-1", 144), ("f24", 115), ("volume-up", 128), ("1", 30), ("-", 45), ("Return", 40), ("forward-delete", 76), ("f1", 58), ("f12", 69),
        ("shift", 225), ("command", 227), ("right-shift", 229), ("right-command", 231)
    ] as [(String, UInt32)])
    func nameIsAKey(_ name: String, _ code: UInt32) throws {
        // Given
        // When
        let sut = try KeyOperator(.down, named: name)
        
        // Then
        #expect(sut.code == code)
        #expect(KeyboardLayout().name(of: code) == name.lowercased())
    }
    
    @Test("every key a keyboard has is named, each once but for the three with two names")
    func everyKeyIsNamed() throws {
        // Given
        let keys = Array(UInt32(4)...115) + [116, 117, 119] + Array(121...129) + [133] + Array(135...139) + Array(144...148) + [155, 163, 182, 183, 187] + Array(208...212) + [216, 217] + Array(224...231)
        
        // When / Then
        for code in keys {
            #expect(try KeyOperator(.down, named: KeyboardLayout().name(of: code)).code == code, "\(code)")
        }
        #expect(Set(KeyboardLayout.named.values).count == KeyboardLayout.named.count - 3)
    }
    
    @Test("a name that takes shift, and one no key has, are refused", arguments: ["A", "!", "ㅎ", "", "middle-shift"])
    func nameThatIsNoOneKeyIsRefused(_ name: String) {
        // Given
        // When
        let refusal = #expect(throws: DigitError.self) { _ = try KeyOperator(.down, named: name) }
        
        // Then
        #expect(refusal?.refusesArgument == true)
    }
    
    // MARK: - Public
    // MARK: - Private
}
