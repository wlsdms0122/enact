//
//  SetPrivacyOperatorTests.swift
//  DigitTests
//
//  Created by JSilver on 8/16/26.
//

@testable import Digit
import Testing

@Suite("A privacy change has something to change")
struct SetPrivacyOperatorTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("a change with no services is refused")
    func privacyChangeNeedsSomethingToChange() {
        // Given
        // When / Then
        #expect(throws: DigitError.self) {
            try SetPrivacyOperator(decision: .grant, bundleID: "com.example", services: [])
        }
    }
    
    // MARK: - Public
    // MARK: - Private
}
