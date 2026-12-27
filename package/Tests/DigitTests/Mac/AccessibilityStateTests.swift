//
//  AccessibilityStateTests.swift
//  DigitTests
//
//  Created by JSilver on 12/25/26.
//

@testable import Digit
import Foundation
import Testing

@Suite("An element of macOS has the states among its own attributes")
struct AccessibilityStateTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("an answer for an attribute the element does not have is none")
    func leavesOutWhatIsNotItsOwn() {
        // Given
        let answers: [String: AnyObject] = [
            "AXSelected": false as NSNumber, "AXExpanded": false as NSNumber, "AXDisclosing": false as NSNumber,
            "AXHelp": 0 as NSNumber, "AXPlaceholderValue": 0 as NSNumber, "AXMenuItemMarkChar": "✓" as NSString
        ]
        
        // When
        let sut = AccessibilityState(answers, of: "AXMenuItem", own: { ["AXRole", "AXMenuItemMarkChar"] }, canSet: { _ in true })
        
        // Then
        #expect(sut.isSelected == nil)
        #expect(sut.isExpanded == nil)
        #expect(sut.placeholder == nil)
        #expect(sut.help == nil)
        #expect(sut.mark as? String == "✓")
    }
    
    @Test("an element that answered nothing is not asked which attributes are its own")
    func asksNothingInVain() {
        // Given
        var hasAsked = false
        
        // When
        let sut = AccessibilityState(
            [:],
            of: "AXButton",
            own: {
                hasAsked = true
                
                return []
            },
            canSet: { _ in true }
        )
        
        // Then
        #expect(!hasAsked)
        #expect(sut.isSelected == nil)
    }
    
    @Test("it is expanded as it says, and a row says it is not only where it can be opened", arguments: [
        ("AXComboBox", ["AXExpanded": false], false, false),
        ("AXGroup", ["AXExpanded": true, "AXDisclosing": false], false, true),
        ("AXDisclosureTriangle", ["AXDisclosing": false], false, false),
        ("AXRow", ["AXDisclosing": true], false, true),
        ("AXRow", ["AXDisclosing": false], true, false),
        ("AXRow", ["AXDisclosing": false], false, nil),
        ("AXRow", ["AXSelected": true], true, nil)
    ] as [(String, [String: Bool], Bool, Bool?)])
    func tellsWhetherItIsExpanded(_ role: String, _ answers: [String: Bool], _ canSet: Bool, _ expected: Bool?) {
        // Given
        // When
        let sut = AccessibilityState(
            answers.mapValues { answer in answer as NSNumber },
            of: role,
            own: { Array(answers.keys) },
            canSet: { attribute in canSet && attribute == "AXDisclosing" }
        )
        
        // Then
        #expect(sut.isExpanded == expected)
    }
    
    // MARK: - Public
    // MARK: - Private
}
