//
//  SimulatorHIDEventTests.swift
//  DigitTests
//
//  Created by JSilver on 11/13/26.
//

@testable import Digit
import FBSimulatorControl
import Foundation
import Testing

@Suite("A drag traces its stroke and comes to rest before it lets go")
struct SimulatorHIDEventTests {
    private struct Touch: Equatable {
        // MARK: - Property
        let down: Bool
        let x: Double
        let y: Double
        
        // MARK: - Initializer
        // MARK: - Public
        // MARK: - Private
    }
    
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("a drag moves along its stroke over its duration, holds at its end a hair across it, and lifts there")
    func aDragLiftsAtRest() throws {
        // Given
        let stroke = try Stroke(start: Point(x: 100, y: 400), end: Point(x: 100, y: 100), duration: 0.3)
        
        // When
        let sut = SimulatorHIDEvent.drag(stroke, delta: 10, hold: 0.1)
        
        // Then
        let events = parts(of: sut)
        let touches = events.compactMap(touch)
        let delays = events.compactMap(delay)
        let held = touches.dropFirst(31).dropLast()
        
        #expect(touches.first == Touch(down: true, x: 100, y: 400))
        #expect(touches.dropFirst().prefix(30).last == Touch(down: true, x: 100, y: 100))
        #expect(held.count == 6)
        #expect(held.allSatisfy { touch in touch.y == 100 && [100, 100.5].contains(touch.x) })
        #expect(Set(held.map(\.x)).count == 2)
        #expect(touches.last == Touch(down: false, x: 100, y: 100))
        #expect(abs(delays.reduce(0, +) - 0.4) < 0.000_001)
    }
    
    @Test("two fingers go down, move and lift together, each at the same part of its way, and the first and the second stay so")
    func twoFingersMoveTogether() throws {
        // Given
        let first = FingerPath(start: Point(x: 100, y: 50), end: Point(x: 100, y: 50))
        let second = FingerPath(start: Point(x: 0, y: 0), end: Point(x: 10, y: 0))
        
        // When
        let sut = SimulatorHIDEvent.twoFingerDrag(first, second, duration: 1, delta: 5, hold: 0)
        
        // Then
        let touches = parts(of: sut).filter { event in
            if case .delay = event { false } else { true }
        }
        
        #expect(touches.prefix(3) == [
            .twoFingerTouch(direction: .down, finger1: CGPoint(x: 100, y: 50), finger2: CGPoint(x: 0, y: 0)),
            .twoFingerTouch(direction: .down, finger1: CGPoint(x: 100, y: 50), finger2: CGPoint(x: 5, y: 0)),
            .twoFingerTouch(direction: .down, finger1: CGPoint(x: 100, y: 50), finger2: CGPoint(x: 10, y: 0))
        ])
        #expect(touches.last == .twoFingerTouch(direction: .up, finger1: CGPoint(x: 100, y: 50), finger2: CGPoint(x: 10, y: 0)))
    }
    
    @Test("a stroke from an edge tells it with every touch")
    func strokeFromAnEdge() throws {
        // Given
        let stroke = try Stroke(start: Point(x: 200, y: 799), end: Point(x: 200, y: 400), duration: 0.2)
        
        // When
        let suts = [
            SimulatorHIDEvent.swipe(stroke, delta: 10, edge: .bottom),
            SimulatorHIDEvent.drag(stroke, delta: 10, hold: 0.1, edge: .bottom)
        ]
        
        // Then
        for sut in suts {
            #expect(parts(of: sut).allSatisfy { event in
                guard case let .touch(_, _, _, edge) = event else { return true }
                
                return edge == .bottom
            })
        }
    }
    
    // MARK: - Public
    // MARK: - Private
    private func parts(of event: SimulatorHIDEvent) -> [SimulatorHIDEvent] {
        event.subEvents?.flatMap(parts) ?? [event]
    }
    
    private func touch(_ event: SimulatorHIDEvent) -> Touch? {
        guard case let .touch(direction, x, y, _) = event else { return nil }
        
        return Touch(down: direction == .down, x: x, y: y)
    }
    
    private func delay(_ event: SimulatorHIDEvent) -> TimeInterval? {
        guard case let .delay(interval) = event else { return nil }
        
        return interval
    }
}
