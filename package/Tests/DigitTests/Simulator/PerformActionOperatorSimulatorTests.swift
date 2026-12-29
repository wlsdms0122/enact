//
//  PerformActionOperatorSimulatorTests.swift
//  DigitTests
//
//  Created by JSilver on 12/30/26.
//

@testable import Digit
import Testing

@Suite("An action of an element on a simulator")
struct PerformActionOperatorSimulatorTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Lifecycle
    // MARK: - Test
    @Test("one the application names once is not refused")
    func anActionNamedOnce() throws {
        // Given
        let sut = try PerformActionOperator(at: Point(x: 1, y: 2), action: "Archive")
        
        // When / Then
        #expect(throws: Never.self) { try sut.refuseUnfit(among: ["Flag", "Archive", "Flag"]) }
    }
    
    @Test("one no element offers, and one of two alike, are refused by the device", arguments: [
        (["Archive"], "no element at the point offers it"),
        ([], "no element at the point offers it"),
        (["Flag", "Flag"], "2 actions of that name")
    ])
    func anUnfitActionIsRefused(names: [String], reason: String) throws {
        // Given
        let sut = try PerformActionOperator(at: Point(x: 1, y: 2), action: "Flag")
        
        // When
        let refusal = #expect(throws: DigitError.self) { try sut.refuseUnfit(among: names) }
        
        // Then
        #expect(refusal?.refusesArgument == false)
        #expect(refusal?.description.contains(reason) == true)
    }
    
    // MARK: - Public
    // MARK: - Private
}
