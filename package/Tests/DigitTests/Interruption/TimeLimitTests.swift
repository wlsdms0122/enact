//
//  TimeLimitTests.swift
//  DigitTests
//
//  Created by JSilver on 12/24/26.
//

@testable import Digit
import Foundation
import Testing

@Suite("TimeLimit Tests")
struct TimeLimitTests {
    private struct Expired: Error {}
    private struct Refused: Error {}
    
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("Work that ends in time gives its value")
    func workInTimeGivesItsValue() async throws {
        // Given
        let sut = TimeLimit(.seconds(30), error: Expired())
        
        // When
        let value = try await sut.wait { 7 }
        
        // Then
        #expect(value == 7)
    }
    
    @Test("Work that fails in time gives its own error")
    func workThatFailsGivesItsError() async {
        // Given
        let sut = TimeLimit(.seconds(30), error: Expired())
        
        // When
        // Then
        await #expect(throws: Refused.self) { try await sut.wait { throw Refused() } }
    }
    
    @Test("Work that never ends and does not heed cancellation fails once the time is up")
    func endlessWorkFailsOnceTimeIsUp() async {
        // Given
        let sut = TimeLimit(.milliseconds(50), error: Expired())
        let gate = Gate()
        
        // When
        // Then
        await #expect(throws: Expired.self) { try await sut.wait { await gate.pass() } }
        await gate.open()
    }
    
    @Test("A cancelled wait ends at once")
    func cancelledWaitEnds() async {
        // Given
        let sut = TimeLimit(.seconds(600), error: Expired())
        let gate = Gate()
        let waiting = Task { try await sut.wait { await gate.pass() } }
        await gate.waitForArrival()
        
        // When
        waiting.cancel()
        
        // Then
        await #expect(throws: CancellationError.self) { try await waiting.value }
        await gate.open()
    }
    
    // MARK: - Public
    // MARK: - Private
}
