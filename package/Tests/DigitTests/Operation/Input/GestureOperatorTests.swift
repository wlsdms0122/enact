//
//  GestureOperatorTests.swift
//  DigitTests
//
//  Created by JSilver on 12/24/26.
//

@testable import Digit
import Foundation
import Testing

@Suite("A gesture is what one finger does from where it goes down to where it lifts")
struct GestureOperatorTests {
    // MARK: - Property
    private let start = Point(x: 1, y: 1)
    
    // MARK: - Initializer
    // MARK: - Test
    @Test("each step goes on from where the one before left the finger")
    func stepsGoOn() throws {
        // Given
        let (corner, end) = (Point(x: 5, y: 1), Point(x: 5, y: 9))
        
        // When
        let sut = try GestureOperator(from: start, steps: [
            .move(to: corner, duration: 1), .rest(duration: 1), .move(to: end, duration: 1)
        ])
        
        // Then
        #expect(sut.path.moves)
        #expect(sut.path.legs == [
            FingerPath(start: start, end: corner), FingerPath(start: corner, end: corner), FingerPath(start: corner, end: end)
        ])
    }
    
    @Test("one with no step, one that goes too far and one that takes too long are refused")
    func whatIsNoGestureIsRefused() throws {
        // Given
        let far = GestureStep.move(to: Point(x: 6_000, y: 1), duration: 1)
        let back = GestureStep.move(to: start, duration: 1)
        let long = GestureStep.rest(duration: 20_000_000)
        
        // When / Then
        _ = try GestureOperator(from: start, steps: [far])
        #expect(throws: DigitError.self) { try GestureOperator(from: start, steps: []) }
        #expect(throws: DigitError.self) { try GestureOperator(from: start, steps: [far, back]) }
        #expect(throws: DigitError.self) { try GestureOperator(from: start, steps: [long, long]) }
        #expect(throws: DigitError.self) { try GestureOperator(from: start, steps: [.rest(duration: 0)]) }
    }
    
    // MARK: - Public
    // MARK: - Private
}
