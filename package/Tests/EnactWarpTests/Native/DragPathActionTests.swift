//
//  DragPathActionTests.swift
//  EnactWarpTests
//
//  Created by JSilver on 12/24/26.
//

import Digit
@testable import EnactWarp
import Foundation
import Testing

@Suite("A drag through points is one gesture at one speed")
struct DragPathActionTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("it goes through every point given, rests at each it passes, and takes the duration before it rests at the end")
    func itGoesThroughEveryPoint() async throws {
        // Given
        let sut = try DeviceStage()
        
        // When
        _ = try await sut.run(verbCall("drag_path", "{ points: \(points([(0, 0), (0.5, 0), (0.5, 0.75)])), duration: 1 }"))
        
        // Then
        let gesture = try #require(sut.backend.performed.first as? GestureOperator).path
        let (first, second) = (gesture.steps[0], gesture.steps[2])
        
        #expect(sut.backend.performed.count == 1)
        #expect(gesture.start == Point(x: 0, y: 0))
        #expect(gesture.steps == [
            .move(to: Point(x: 200, y: 0), duration: first.duration),
            .rest(duration: gesture.steps[1].duration),
            .move(to: Point(x: 200, y: 600), duration: second.duration),
            .rest(duration: 0.2)
        ])
        #expect(abs(second.duration / first.duration - 3) < 0.000_001)
        #expect(abs(gesture.steps.dropLast().reduce(0) { total, step in total + step.duration } - 1) < 0.000_001)
    }
    
    @Test("many points close together take no longer than the duration, and move for half of it")
    func aCurveTakesItsDuration() async throws {
        // Given
        let sut = try DeviceStage()
        let curve = (0...100).map { step in (Double(step) / 100, 0.5) }
        
        // When
        _ = try await sut.run(verbCall("drag_path", "{ points: \(points(curve)), duration: 1 }"))
        
        // Then
        let gesture = try #require(sut.backend.performed.first as? GestureOperator).path
        let moving = gesture.steps.reduce(0) { total, step in
            if case .move = step { total + step.duration } else { total }
        }
        
        #expect(abs(gesture.steps.dropLast().reduce(0) { total, step in total + step.duration } - 1) < 0.000_001)
        #expect(abs(moving - 0.5) < 0.000_001)
    }
    
    @Test("a path through fewer than two points, one that goes nowhere and one that takes no time are refused, and nothing is touched", arguments: [
        ([(0.5, 0.5)], 1),
        ([], 1),
        ([(0.5, 0.5), (0.5, 0.5)], 1),
        ([(0.5, 0.5), (0.6, 0.5)], 0),
        ([(0.5, 0.5), (1.5, 0.5)], 1)
    ] as [([(Double, Double)], Double)])
    func whatIsNoPathIsRefused(_ given: [(Double, Double)], _ duration: Double) async throws {
        // Given
        let sut = try DeviceStage()
        
        // When
        let failure = await #expect(throws: StepFailure.self) {
            _ = try await sut.run(verbCall("drag_path", "{ points: \(points(given)), duration: \(duration) }"))
        }
        
        // Then
        #expect(failure?.kind == .argumentRefused)
        #expect(sut.backend.performed.isEmpty)
    }
    
    // MARK: - Public
    // MARK: - Private
    private func points(_ given: [(Double, Double)]) -> String {
        "[" + given.map { x, y in "{ struct: { x: \(x), y: \(y) } }" }.joined(separator: ", ") + "]"
    }
}
