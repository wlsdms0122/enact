//
//  StrokeTests.swift
//  DigitTests
//
//  Created by JSilver on 8/16/26.
//

@testable import Digit
import Testing

@Suite("A stroke takes time and goes somewhere")
struct StrokeTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("a stroke with no duration is refused")
    func aStrokeNeedsTime() {
        // Given
        let from = Point(x: 0, y: 0)
        let to = Point(x: 10, y: 10)
        
        // When / Then
        #expect(throws: DigitError.self) { try Stroke(start: from, end: to, duration: 0) }
        #expect(throws: Never.self) { try Stroke(start: from, end: to, duration: 0.3) }
    }
    
    @Test("a stroke that ends where it starts is refused")
    func aStrokeNeedsSomewhereToGo() {
        // Given
        let spot = Point(x: 12, y: 34)
        
        // When / Then
        #expect(throws: DigitError.self) { try Stroke(start: spot, end: spot, duration: 0.3) }
        #expect(throws: Never.self) {
            try Stroke(start: spot, end: Point(x: spot.x, y: spot.y + 1), duration: 0.3)
        }
    }
    
    @Test("a stroke longer than a finger goes, or that lasts for no number of seconds, is refused", arguments: [
        (1e300, 0.3), (10_001, 0.3), (.infinity, 0.3), (.nan, 0.3), (10, .infinity), (10, 1e21)
    ] as [(Double, Double)])
    func aStrokeHasBounds(_ x: Double, _ duration: Double) {
        // Given
        // When
        let refusal = #expect(throws: DigitError.self) {
            try Stroke(start: Point(x: 0, y: 0), end: Point(x: x, y: 0), duration: duration)
        }
        
        // Then
        #expect(refusal?.refusesArgument == true)
    }
    
    // MARK: - Public
    // MARK: - Private
}
