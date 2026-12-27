//
//  RaisingCallTests.swift
//  DigitTests
//
//  Created by JSilver on 12/26/26.
//

@testable import Digit
import Foundation
import Testing

@Suite("A call that raises is a failure and not the end of the process")
struct RaisingCallTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("what the call answers is given back, and what it raised is thrown with its reason")
    func catches() throws {
        // Given
        let sut = RaisingCall()
        
        // When
        let answer = try sut.run { 7 }
        let failure = #expect(throws: DigitError.self) {
            try sut.run { NSException(name: .internalInconsistencyException, reason: "out of turn").raise() }
        }
        
        // Then
        #expect(answer == 7)
        #expect("\(try #require(failure))".contains("out of turn"))
    }
    
    // MARK: - Public
    // MARK: - Private
}
