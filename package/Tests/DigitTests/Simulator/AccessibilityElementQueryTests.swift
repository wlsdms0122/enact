//
//  AccessibilityElementQueryTests.swift
//  DigitTests
//
//  Created by JSilver on 12/24/26.
//

import CoreGraphics
@testable import Digit
import FBSimulatorAX
import Testing

@Suite("A read at a point is of a point on the screen")
struct AccessibilityElementQueryTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("a point on the screen is asked for")
    func aPointOnTheScreenIsAsked() throws {
        // Given
        let screen = try Screen(width: 402, height: 874)
        
        // When
        let sut = try AccessibilityElementQuery.element(at: Point(x: 401, y: 0), on: screen)
        
        // Then
        #expect(sut == .point(CGPoint(x: 401, y: 0)))
    }
    
    @Test("a point off it is refused as the argument's fault, one at its width or height among them", arguments: [
        Point(x: 5000, y: 5000), Point(x: 402, y: 100), Point(x: 100, y: 874), Point(x: -1, y: 100)
    ])
    func aPointOffTheScreenIsRefused(_ point: Point) throws {
        // Given
        let screen = try Screen(width: 402, height: 874)
        
        // When
        let refusal = #expect(throws: DigitError.self) { _ = try AccessibilityElementQuery.element(at: point, on: screen) }
        
        // Then
        #expect(refusal?.refusesArgument == true)
    }
    
    // MARK: - Public
    // MARK: - Private
}
