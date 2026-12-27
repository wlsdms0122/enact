//
//  TwoFingerDragOperatorTests.swift
//  DigitTests
//
//  Created by JSilver on 12/23/26.
//

@testable import Digit
import Foundation
import Testing

@Suite("Two fingers drag along a way each")
struct TwoFingerDragOperatorTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("one finger may stay, and a gesture that goes nowhere, takes no time or has both fingers at one point is refused")
    func whatIsNoGestureIsRefused() throws {
        // Given
        let still = FingerPath(start: Point(x: 1, y: 1), end: Point(x: 1, y: 1))
        let moving = FingerPath(start: Point(x: 5, y: 1), end: Point(x: 9, y: 1))
        let meeting = FingerPath(start: Point(x: 5, y: 1), end: Point(x: 1, y: 1))
        
        // When / Then
        _ = try TwoFingerDragOperator(still, moving, duration: 0.5)
        #expect(throws: DigitError.self) { try TwoFingerDragOperator(still, moving, duration: 0) }
        #expect(throws: DigitError.self) {
            try TwoFingerDragOperator(still, FingerPath(start: Point(x: 5, y: 1), end: Point(x: 5, y: 1)), duration: 0.5)
        }
        #expect(throws: DigitError.self) { try TwoFingerDragOperator(still, meeting, duration: 0.5) }
        #expect(throws: DigitError.self) { try TwoFingerDragOperator(moving, moving, duration: 0.5) }
        #expect(throws: DigitError.self) { try TwoFingerDragOperator(still, moving, duration: .infinity) }
        #expect(throws: DigitError.self) {
            try TwoFingerDragOperator(still, FingerPath(start: Point(x: 5, y: 1), end: Point(x: 1e300, y: 1)), duration: 0.5)
        }
    }
    
    // MARK: - Public
    // MARK: - Private
}
