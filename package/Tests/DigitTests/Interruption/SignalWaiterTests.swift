//
//  SignalWaiterTests.swift
//  DigitTests
//
//  Created by JSilver on 8/16/26.
//

@testable import Digit
import Foundation
import Testing

@Suite("A signal waiter takes signal handling over and gives it back")
struct SignalWaiterTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("arming ignores the signal and disarming restores what was there")
    func disarmingPutsTheHandlingBack() {
        // Given
        let ignoring = unsafeBitCast(SIG_IGN, to: UInt.self)
        let before = disposition(of: SIGTERM)
        
        // When
        let sut = SignalWaiter([SIGTERM])
        
        // Then
        #expect(disposition(of: SIGTERM) == ignoring, "arming has to stop the default from running")
        
        // When
        sut.disarm()
        
        // Then
        #expect(disposition(of: SIGTERM) == before, "disarming has to restore what was there before")
    }
    
    @Test("one disarmed inside another leaves the signal the other's, though it arrived")
    func disarmingLeavesTheSignalToTheOther() async {
        // Given
        let other = SignalWaiter([SIGUSR1])
        defer { other.disarm() }
        
        let sut = SignalWaiter([SIGUSR1])
        
        kill(getpid(), SIGUSR1)
        await sut.wait()
        
        // When
        sut.disarm()
        
        // Then
        #expect(disposition(of: SIGUSR1) == unsafeBitCast(SIG_IGN, to: UInt.self))
    }
    
    @Test("work is cancelled by a signal, and whoever waits after a wait was cancelled is still told of one")
    func aSignalCancelsWork() async {
        // Given
        let sut = SignalWaiter([SIGUSR2])
        defer { sut.disarm() }
        
        let given = Task { await sut.wait() }
        given.cancel()
        await given.value
        
        // When
        let work = Task { try await sut.cancelling { try await Task.sleep(for: .seconds(600)) } }
        let other = Task { await sut.wait() }
        kill(getpid(), SIGUSR2)
        
        // Then
        await #expect(throws: CancellationError.self) { try await work.value }
        await other.value
    }
    
    @Test("work that ends gives its value, and leaves the signal to be waited for")
    func workThatEndsGivesItsValue() async throws {
        // Given
        let sut = SignalWaiter([SIGWINCH])
        defer { sut.disarm() }
        
        // When
        let value = try await sut.cancelling { 7 }
        
        // Then
        #expect(value == 7)
        #expect(!sut.hasArrived)
    }
    
    // MARK: - Public
    // MARK: - Private
    private func disposition(of number: Int32) -> UInt {
        let current = signal(number, SIG_IGN)
        signal(number, current)
        
        return unsafeBitCast(current, to: UInt.self)
    }
}
