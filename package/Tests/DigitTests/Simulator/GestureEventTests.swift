//
//  GestureEventTests.swift
//  DigitTests
//
//  Created by JSilver on 12/24/26.
//

import FBSimulatorControl
import Foundation
import Testing
@testable import Digit

@Suite("Each gesture is the event its operation asks for")
struct GestureEventTests {
    // MARK: - Property
    private let screen: Screen
    // It begins at the bottom edge.
    private let stroke: Stroke
    
    // MARK: - Initializer
    init() throws {
        screen = try Screen(width: 400, height: 800)
        stroke = try Stroke(start: Point(x: 200, y: 799), end: Point(x: 200, y: 499), duration: 1)
    }
    
    // MARK: - Test
    @Test("a swipe lifts right after its last move, from the edge it begins at")
    func swipeLiftsMoving() {
        // When
        let sut = SimulatorHIDEvent.gesture(SwipeOperator(stroke), on: screen).subEvents ?? []
        
        // Then
        #expect(Array(sut.suffix(2)) == [
            .touch(direction: .down, x: 200, y: 499, edge: .bottom),
            .touch(direction: .up, x: 200, y: 499, edge: .bottom)
        ])
        #expect(sut.filter { event in event == .touch(direction: .down, x: 200, y: 499, edge: .bottom) }.count == 1)
        #expect(abs(delay(of: sut) - 1) < 0.000_001)
        #expect(edges(of: sut) == [.bottom])
    }
    
    @Test("a drag rests before it lifts, from the edge it begins at")
    func dragLiftsAtRest() {
        // When
        let sut = SimulatorHIDEvent.gesture(DragOperator(stroke), on: screen).subEvents ?? []
        
        // Then
        #expect(abs(delay(of: sut) - 1.2) < 0.000_001)
        #expect(edges(of: sut) == [.bottom])
    }
    
    @Test("a slider is moved by a drag from no edge, and not where it already is")
    func sliderIsDragged() throws {
        // Given
        let rail = Element.Frame(x: 0, y: 780, width: 330, height: 20)
        let moving = try MoveSliderOperator(frame: rail, from: 0, to: 1, duration: 0.4)
        let staying = try MoveSliderOperator(frame: rail, from: 1, to: 1, duration: 0.4)
        
        // When
        let sut = try #require(try SimulatorHIDEvent.gesture(moving)).subEvents ?? []
        
        // Then
        #expect(sut.last == .touch(direction: .up, x: 315, y: 790))
        #expect(abs(delay(of: sut) - 0.6) < 0.000_001)
        #expect(edges(of: sut) == [SimulatorHIDEdge.none])
        #expect(try SimulatorHIDEvent.gesture(staying) == nil)
    }
    
    @Test("two fingers rest together before they lift, each about its own end")
    func twoFingersRestTogether() throws {
        // Given
        let operation = try TwoFingerDragOperator(
            FingerPath(start: Point(x: 100, y: 400), end: Point(x: 50, y: 400)),
            FingerPath(start: Point(x: 300, y: 400), end: Point(x: 350, y: 400)),
            duration: 0.5
        )
        
        // When
        let sut = SimulatorHIDEvent.gesture(operation).subEvents ?? []
        let resting = sut.suffix(25).compactMap { event -> [CGPoint]? in
            guard case let .twoFingerTouch(.down, first, second) = event else { return nil }
            
            return [first, second]
        }
        
        // Then
        #expect(abs(delay(of: sut) - 0.7) < 0.000_001)
        #expect(resting.count == 12)
        #expect(resting.allSatisfy { points in abs(points[0].x - 50) < 0.001 && abs(points[1].x - 350) < 0.001 })
        #expect(Set(resting.map { points in points[0].y }).count == 2)
    }
    
    @Test("a tap and a long press off the screen are refused, its far edges among what is off it", arguments: [
        Point(x: 5000, y: 400), Point(x: 400, y: 400), Point(x: 200, y: 800), Point(x: -1, y: 400), Point(x: .nan, y: 400)
    ])
    func pressOffTheScreenIsRefused(_ point: Point) {
        // When
        let refusals = [
            #expect(throws: DigitError.self) { try SimulatorHIDEvent.gesture(TapOperator(at: point), on: screen) },
            #expect(throws: DigitError.self) {
                try SimulatorHIDEvent.gesture(LongPressOperator(at: point, duration: 1), on: screen)
            }
        ]
        
        // Then
        #expect(refusals.allSatisfy { refusal in refusal?.refusesArgument == true })
    }
    
    @Test("a tap and a long press at the edge of the screen come from no edge")
    func pressAtTheEdgeIsOnTheScreen() throws {
        // Given
        let point = Point(x: 399, y: 799)
        
        // When
        let tap = try SimulatorHIDEvent.gesture(TapOperator(at: point), on: screen)
        let press = try SimulatorHIDEvent.gesture(LongPressOperator(at: point, duration: 2), on: screen)
        
        // Then
        #expect(tap == .tapAt(x: 399, y: 799))
        #expect(press == .tapAt(x: 399, y: 799, duration: 2))
    }
    
    @Test("a down of one finger comes from the edge it is at, and no other phase and no two fingers do", arguments: [
        (TouchOperator(.down, at: Point(x: 200, y: 799)), .bottom),
        (TouchOperator(.move, at: Point(x: 200, y: 799)), nil),
        (TouchOperator(.down, at: Point(x: 200, y: 799), and: Point(x: 100, y: 799)), nil),
        (TouchOperator(.down, at: Point(x: 200, y: 400)), nil)
    ] as [(TouchOperator, ScreenEdge?)])
    func touchComesFromAnEdge(_ sut: TouchOperator, _ edge: ScreenEdge?) {
        // When / Then
        #expect(sut.edge(on: screen) == edge)
    }
    
    // MARK: - Private
    private func delay(of events: [SimulatorHIDEvent]) -> TimeInterval {
        events.reduce(0) { total, event in
            guard case let .delay(interval) = event else { return total }
            
            return total + interval
        }
    }
    
    private func edges(of events: [SimulatorHIDEvent]) -> Set<SimulatorHIDEdge> {
        Set(events.compactMap { event in
            guard case let .touch(_, _, _, edge) = event else { return nil }
            
            return edge
        })
    }
}
