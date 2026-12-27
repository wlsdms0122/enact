//
//  RoleMacTests.swift
//  DigitTests
//
//  Created by JSilver on 12/25/26.
//

@testable import Digit
import Foundation
import Testing

@Suite("A role of macOS is told as one of Digit's")
struct RoleMacTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("a subrole is looked for before a role, and what neither names is unknown", arguments: [
        ("AXTextField", "AXSecureTextField", .secureField),
        ("AXTextField", "AXSearchField", .field),
        ("AXButton", "AXCloseButton", .button),
        ("AXPopUpButton", nil, .picker),
        ("AXRadioButton", nil, .toggle),
        ("AXWebArea", nil, .web),
        ("AXButton", "AXSwitch", .toggle),
        ("AXDateTimeArea", nil, .picker),
        ("AXGrid", nil, .container),
        ("AXIncrementor", nil, .stepper),
        ("AXScrollBar", nil, .scrollBar),
        ("AXSplitter", nil, .separator),
        ("AXValueIndicator", nil, .thumb),
        ("AXRuler", nil, .unknown),
        (nil, nil, .unknown)
    ] as [(String?, String?, Role)])
    func namesARole(_ role: String?, _ subrole: String?, _ expected: Role) {
        // Given
        // When / Then
        #expect(Role(macRole: role, subrole: subrole) == expected)
    }
    
    // MARK: - Public
    // MARK: - Private
}
