//
//  MacKeyboardTests.swift
//  DigitTests
//
//  Created by JSilver on 12/25/26.
//

@testable import Digit
import Foundation
import Testing

@Suite("A Mac has the keys its specification gives it")
struct MacKeyboardTests {
    // MARK: - Property
    private static let named = [
        "space", "intl-backslash", "intl-ro", "intl-yen", "return", "escape", "delete", "forward-delete", "tab", "up",
        "down", "left", "right", "home", "end", "page-up", "page-down", "help", "context-menu", "numpad-add",
        "numpad-subtract", "numpad-multiply", "numpad-divide", "numpad-decimal", "numpad-comma", "numpad-equal",
        "numpad-enter", "numpad-clear"
    ]
    
    // MARK: - Initializer
    // MARK: - Test
    @Test("each of them has a number of its own, and every other key is the device's refusal")
    func hasItsKeys() throws {
        // Given
        let sut = MacKeyboard()
        let layout = KeyboardLayout()
        let typing = "abcdefghijklmnopqrstuvwxyz0123456789-=[]\\;'`,./".map(String.init)
        let keys = typing + Self.named + (1...20).map { "f\($0)" } + (0...9).map { "numpad-\($0)" }
        
        // When
        let codes = try keys.map { key in try sut.code(of: layout.knownPress(named: key)) }
        let others = KeyboardLayout.names.filter { name in !keys.contains(name) && !["enter", "esc", "backspace"].contains(name) }
        
        // Then
        #expect(Set(codes).count == keys.count)
        for name in others {
            let refusal = #expect(throws: DigitError.self, "\(name)") { _ = try sut.code(of: layout.knownPress(named: name)) }
            
            #expect(refusal?.refusesArgument == false)
        }
    }
    
    // MARK: - Public
    // MARK: - Private
}
