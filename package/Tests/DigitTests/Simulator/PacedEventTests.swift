//
//  PacedEventTests.swift
//  DigitTests
//
//  Created by JSilver on 12/24/26.
//

@testable import Digit
import FBSimulatorControl
import Foundation
import Testing

@Suite("The parts of an event are given on time")
struct PacedEventTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("every part but a delay is given, in order, whatever it is inside")
    func givesEveryPart() async throws {
        // Given
        let (down, up) = (
            SimulatorHIDEvent.touch(direction: .down, x: 1, y: 2),
            SimulatorHIDEvent.touch(direction: .up, x: 1, y: 2)
        )
        let sut = PacedEvent(.composite([down, .composite([.delay(0.001), down]), .delay(0.001), up]))
        
        // When
        var given: [SimulatorHIDEvent] = []
        
        for try await event in sut { given.append(event) }
        
        // Then
        #expect(given == [down, down, up])
    }
    
    @Test("many short delays take as long as they add up to, and so does one that nothing follows")
    func takesWhatTheDelaysAddUpTo() async throws {
        // Given
        let touch = SimulatorHIDEvent.touch(direction: .down, x: 1, y: 2)
        let sut = PacedEvent(.composite((0..<500).flatMap { _ in [.delay(0.001), touch] } + [.delay(0.1)]))
        
        // When
        let elapsed = try await ContinuousClock().measure {
            for try await _ in sut {}
        }
        
        // Then
        #expect(elapsed >= .milliseconds(600))
        #expect(elapsed < .milliseconds(700))
    }
    
    @Test("a delay is counted from when what is before it was sent")
    func countsFromTheFirstDelay() async throws {
        // Given
        let clock = ContinuousClock()
        let down = SimulatorHIDEvent.touch(direction: .down, x: 1, y: 2)
        var sut = PacedEvent(.composite([down, .delay(0.1), down])).makeAsyncIterator()
        
        // When
        _ = try await sut.next()
        try await clock.sleep(for: .milliseconds(200))
        
        let elapsed = try await clock.measure { _ = try await sut.next() }
        
        // Then
        #expect(elapsed >= .milliseconds(100))
    }
    
    @Test("an event inside it takes as long as it says, however late it begins, and what is late before it is caught up with")
    func keepsTheTimeOfAnEventInside() async throws {
        // Given
        let clock = ContinuousClock()
        let down = SimulatorHIDEvent.touch(direction: .down, x: 1, y: 2)
        var sut = PacedEvent(.composite([
            down, .delay(0.01), down, .delay(0.01), down, .composite([.delay(0.1), down])
        ])).makeAsyncIterator()
        
        // When
        _ = try await sut.next()
        _ = try await sut.next()
        try await clock.sleep(for: .milliseconds(300))
        
        let late = try await clock.measure { _ = try await sut.next() }
        let inside = try await clock.measure { _ = try await sut.next() }
        
        // Then
        #expect(late < .milliseconds(5))
        #expect(inside >= .milliseconds(100))
    }
    
    @Test("one that is stopped gives no more")
    func stopsWhereItIsCancelled() async throws {
        // Given
        let sut = PacedEvent(.composite([.delay(60), .touch(direction: .down, x: 1, y: 2)]))
        
        // When
        let task = Task { for try await _ in sut { Issue.record("a part was given") } }
        
        task.cancel()
        
        // Then
        await #expect(throws: CancellationError.self) { try await task.value }
    }
    
    // MARK: - Public
    // MARK: - Private
}
