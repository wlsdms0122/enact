//
//  HingeAngleTests.swift
//  DigitTests
//
//  Created by JSilver on 12/24/26.
//

@testable import Digit
import Foundation
import Testing

@Suite("The angle of a hinge")
struct HingeAngleTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("a hinge goes from closed to flat", arguments: [0.0, 0.5, 90, 180])
    func anAngleOfAHingeIsTaken(_ degrees: Double) throws {
        // Given
        // When
        let sut = try SetHingeAngleOperator(degrees: degrees)
        
        // Then
        #expect(sut.angle.degrees == degrees)
    }
    
    @Test("an angle no hinge has is refused by its name", arguments: [-0.1, 180.1, .nan, .infinity])
    func anAngleBeyondAHingeIsRefused(_ degrees: Double) throws {
        // Given
        // When
        let error = #expect(throws: DigitError.self) { try SetHingeAngleOperator(degrees: degrees) }
        
        // Then
        #expect(try #require(error).refusesArgument)
        #expect("\(try #require(error))".contains("angle"))
    }
    
    @Test("in JSON it is the number of its degrees")
    func itIsANumberInJSON() throws {
        // Given
        let sut = try HingeAngle(degrees: 90)
        
        // When
        let json = try JSONEncoder().encode(sut)
        
        // Then
        #expect(String(decoding: json, as: UTF8.self) == "90")
    }
    
    // MARK: - Public
    // MARK: - Private
}
