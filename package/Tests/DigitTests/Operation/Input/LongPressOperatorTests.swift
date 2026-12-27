//
//  LongPressOperatorTests.swift
//  DigitTests
//
//  Created by JSilver on 8/16/26.
//

@testable import Digit
import Testing

@Suite("A long press takes time")
struct LongPressOperatorTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("a press of a point or a button held for no time, for longer than a year or for no number is refused", arguments: [
        0, -1, .infinity, 1e21, 31_536_001, .nan
    ] as [Double])
    func aPressNeedsTime(_ duration: Double) {
        // Given
        // When
        let refusals = [
            #expect(throws: DigitError.self) { try LongPressOperator(at: Point(x: 0, y: 0), duration: duration) },
            #expect(throws: DigitError.self) { try LongPressButtonOperator(.side, duration: duration) }
        ]
        
        // Then
        #expect(refusals.allSatisfy { refusal in refusal?.refusesArgument == true })
    }
    
    @Test("a press may last a year")
    func aPressMayLastAYear() {
        // Given
        // When / Then
        #expect(throws: Never.self) { try LongPressOperator(at: Point(x: 0, y: 0), duration: 31_536_000) }
    }
    
    // MARK: - Public
    // MARK: - Private
}
