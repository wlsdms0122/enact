//
//  PointTests.swift
//  DigitCLITests
//
//  Created by JSilver on 8/16/26.
//

import Digit
@testable import DigitCLI
import Testing

@Suite("A point argument is exactly two numbers")
struct PointTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("two numbers are a point")
    func twoNumbersAreAPoint() throws {
        // Given
        // When
        let point = try #require(Point(argument: "100,200"))
        
        // Then
        #expect(point.x == 100)
        #expect(point.y == 200)
    }
    
    @Test("an empty field, and one that is no place, is refused", arguments: [",100,200", "100,,200", "100,200,", "nan,1", "1,inf"])
    func aFieldThatIsNoPlaceIsRefused(argument: String) {
        // Given
        // When / Then
        #expect(Point(argument: argument) == nil)
    }
    
    // MARK: - Public
    // MARK: - Private
}
