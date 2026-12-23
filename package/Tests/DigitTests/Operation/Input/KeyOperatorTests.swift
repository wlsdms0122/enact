//
//  KeyOperatorTests.swift
//  DigitTests
//
//  Created by JSilver on 12/23/26.
//

import Foundation
import Testing
@testable import Digit

@Suite("A key phase names one key")
struct KeyOperatorTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("a character, a named key, a modifier and a key on the right are each one key", arguments: [
        ("a", 4), ("1", 30), ("-", 45), ("Return", 40), ("forward-delete", 76), ("f1", 58), ("f12", 69),
        ("shift", 225), ("command", 227), ("right-shift", 229), ("right-command", 231)
    ] as [(String, UInt32)])
    func nameIsAKey(_ name: String, _ code: UInt32) throws {
        // When
        let sut = try KeyOperator(.down, named: name)
        
        // Then
        #expect(sut.code == code)
        #expect(KeyboardLayout().name(of: code) == name.lowercased())
    }
    
    @Test("a name that takes shift, and one no key has, are refused", arguments: ["A", "!", "ㅎ", "", "middle-shift"])
    func nameThatIsNoOneKeyIsRefused(_ name: String) {
        // When
        let refusal = #expect(throws: DigitError.self) { _ = try KeyOperator(.down, named: name) }
        
        // Then
        #expect(refusal?.refusesArgument == true)
    }
}
