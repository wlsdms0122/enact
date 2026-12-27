//
//  HingeScreenTests.swift
//  DigitTests
//
//  Created by JSilver on 12/24/26.
//

import CoreGraphics
@testable import Digit
import Testing

@Suite("A hinge brings up one of a device's screens")
struct HingeScreenTests {
    // MARK: - Property
    private static let outer = CGSize(width: 466, height: 678)
    private static let inner = CGSize(width: 669, height: 951)
    
    // MARK: - Initializer
    // MARK: - Test
    @Test("folded it is the outer screen and unfolded the inner, whichever way each is turned", arguments: [
        (Hinge.folded, outer, true),
        (.folded, inner, false),
        (.unfolded, inner, true),
        (.unfolded, outer, false),
        (.unfolded, CGSize(width: 951, height: 669), true)
    ])
    func eachHingeHasItsScreen(_ sut: Hinge, _ screen: CGSize, _ expected: Bool) {
        // Given
        // When
        let shows = sut.shows(on: screen, of: [Self.outer, Self.inner])
        
        // Then
        #expect(shows == expected)
    }
    
    // MARK: - Public
    // MARK: - Private
}
