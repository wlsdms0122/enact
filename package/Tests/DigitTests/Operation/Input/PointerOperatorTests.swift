//
//  PointerOperatorTests.swift
//  DigitTests
//
//  Created by JSilver on 12/25/26.
//

@testable import Digit
import Foundation
import Testing

@Suite("An operation of the pointer is refused where it is made")
struct PointerOperatorTests {
    // MARK: - Property
    private static let point = Point(x: 1, y: 2)
    
    // MARK: - Initializer
    // MARK: - Test
    @Test("a count is 1 to 3", arguments: [(0, true), (1, false), (3, false), (4, true)])
    func boundsTheCount(_ count: Int, _ isRefused: Bool) {
        // Given
        // When
        let refusal = refusal { _ = try ClickOperator(window: 1, at: Self.point, count: count) }
        
        // Then
        #expect((refusal?.refusesArgument == true) == isRefused)
    }
    
    @Test("a scroll goes somewhere, and no further than 10,000 points either way", arguments: [
        (0, 0, true), (0, 1, false), (-10_000, 10_000, false), (10_001, 0, true), (0, -10_001, true)
    ])
    func boundsTheScroll(_ dx: Int, _ dy: Int, _ isRefused: Bool) {
        // Given
        // When
        let refusal = refusal { _ = try ScrollOperator(window: 1, at: Self.point, dx: dx, dy: dy) }
        
        // Then
        #expect((refusal?.refusesArgument == true) == isRefused)
    }
    
    @Test("an empty text and an empty action are refused")
    func refusesNothing() {
        // Given
        // When / Then
        #expect(refusal { _ = try InsertTextOperator(window: 1, "") }?.refusesArgument == true)
        #expect(refusal { _ = try PerformActionOperator(window: 1, at: Self.point, action: "") }?.refusesArgument == true)
        #expect(refusal { _ = try ListWindowsOperator(bundleID: "") }?.refusesArgument == true)
    }
    
    // MARK: - Public
    // MARK: - Private
    private func refusal(of make: () throws -> Void) -> DigitError? {
        do {
            try make()
            
            return nil
        } catch {
            return error as? DigitError
        }
    }
}
