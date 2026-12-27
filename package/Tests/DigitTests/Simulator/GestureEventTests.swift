//
//  GestureEventTests.swift
//  DigitTests
//
//  Created by JSilver on 12/24/26.
//

@testable import Digit
import FBSimulatorControl
import Foundation
import Testing

@Suite("Each gesture is the event its operation asks for")
struct GestureEventTests {
    // MARK: - Property
    private let screen: Screen
    /// It begins at the bottom edge.
    private let stroke: Stroke
    
    // MARK: - Initializer
    init() throws {
        screen = try Screen(width: 400, height: 800)
        stroke = try Stroke(start: Point(x: 200, y: 799), end: Point(x: 200, y: 499), duration: 1)
    }
    
    // MARK: - Test
    @Test("a swipe lifts right after its last move, from the edge it begins at")
    func swipeLiftsMoving() {
        // Given
        // When
        let sut = parts(of: SimulatorHIDEvent.gesture(SwipeOperator(stroke), on: screen))
        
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
        // Given
        // When
        let sut = parts(of: SimulatorHIDEvent.gesture(DragOperator(stroke), on: screen))
        
        // Then
        #expect(abs(delay(of: sut) - 1.2) < 0.000_001)
        #expect(edges(of: sut) == [.bottom])
    }
    
    @Test("a gesture takes its steps in order, resting before it moves and at each corner, and lifts at the last point")
    func gestureTakesItsSteps() throws {
        // Given
        let corner = Point(x: 200, y: 100)
        let operation = try GestureOperator(from: Point(x: 200, y: 400), steps: [
            .rest(duration: 0.6),
            .move(to: corner, duration: 1),
            .rest(duration: 1.0 / 30),
            .move(to: Point(x: 300, y: 100), duration: 0.5),
            .rest(duration: 2)
        ])
        
        // When
        let sut = parts(of: try SimulatorHIDEvent.gesture(operation, on: screen))
        
        // Then
        #expect(sut.prefix(2) == [.touch(direction: .down, x: 200, y: 400), .delay(0.6)])
        #expect(sut.filter { event in event == .touch(direction: .down, x: corner.x, y: corner.y) }.count == 3)
        #expect(sut.suffix(2) == [.delay(1.8), .touch(direction: .up, x: 300, y: 100)])
        #expect(abs(delay(of: sut) - (0.6 + 1 + 1.0 / 30 + 0.5 + 2)) < 0.000_001)
        #expect(sut.filter { event in
            if case .touch(.up, _, _, _) = event { true } else { false }
        }.count == 1)
    }
    
    @Test("the rest before a gesture lifts has a time of its own, and one before another move does not")
    func onlyTheLastRestHasItsOwnTime() throws {
        // Given
        let operation = try GestureOperator(from: Point(x: 200, y: 400), steps: [
            .move(to: Point(x: 200, y: 100), duration: 1),
            .rest(duration: 0.1),
            .move(to: Point(x: 300, y: 100), duration: 0.5),
            .rest(duration: 0.2)
        ])
        
        // When
        let sut = try SimulatorHIDEvent.gesture(operation, on: screen).subEvents ?? []
        
        // Then
        #expect(sut.indices.filter { index in sut[index].subEvents != nil } == [sut.count - 2])
    }
    
    @Test("a gesture whose last step moves is a swipe, and one that then rests is a drag")
    func gestureIsWhatItsStepsAre() throws {
        // Given
        let move = GestureStep.move(to: stroke.end, duration: stroke.duration)
        let drag = try GestureOperator(from: stroke.start, steps: [move, .rest(duration: 0.2)])
        let swipe = try GestureOperator(from: stroke.start, steps: [move])
        
        // When / Then
        #expect(try SimulatorHIDEvent.gesture(drag, on: screen) == .gesture(DragOperator(stroke), on: screen))
        #expect(try SimulatorHIDEvent.gesture(swipe, on: screen) == .swipe(stroke, delta: 1, edge: .bottom))
    }
    
    @Test("a gesture that never moves comes from no edge, and is refused off the screen")
    func gestureThatStaysIsAPress() throws {
        // Given
        let rest = GestureStep.rest(duration: 1)
        
        // When
        let sut = try SimulatorHIDEvent.gesture(GestureOperator(from: stroke.start, steps: [rest]), on: screen)
        
        // Then
        #expect(sut == .tapAt(x: 200, y: 799, duration: 1))
        #expect(throws: DigitError.self) {
            try SimulatorHIDEvent.gesture(GestureOperator(from: Point(x: 200, y: 900), steps: [rest]), on: screen)
        }
    }
    
    @Test("a slider is moved by a drag from no edge, and not where it already is")
    func sliderIsDragged() throws {
        // Given
        let rail = Element.Frame(x: 0, y: 780, width: 330, height: 20)
        let moving = try MoveSliderOperator(frame: rail, from: 0, to: 1, duration: 0.4)
        let staying = try MoveSliderOperator(frame: rail, from: 1, to: 1, duration: 0.4)
        
        // When
        let sut = parts(of: try #require(try SimulatorHIDEvent.gesture(moving)))
        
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
        let sut = parts(of: SimulatorHIDEvent.gesture(operation))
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
        // Given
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
        // Given
        // When / Then
        #expect(sut.edge(on: screen) == edge)
    }
    
    // MARK: - Public
    // MARK: - Private
    private func parts(of event: SimulatorHIDEvent) -> [SimulatorHIDEvent] {
        event.subEvents?.flatMap(parts) ?? [event]
    }
    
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
