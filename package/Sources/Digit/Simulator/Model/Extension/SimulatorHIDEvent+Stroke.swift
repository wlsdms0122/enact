//
//  SimulatorHIDEvent+Stroke.swift
//  Digit
//
//  Created by JSilver on 8/16/26.
//

import FBSimulatorControl
import Foundation

extension SimulatorHIDEvent {
    private static let sway: Double = 0.5
    
    /// The finger lifts right after its last move, so content that scrolls goes on.
    static func swipe(_ stroke: Stroke, delta: Double, edge: SimulatorHIDEdge = .none) -> SimulatorHIDEvent {
        let path = FingerPath(start: stroke.start, end: stroke.end)
        let touch = { (direction: SimulatorHIDDirection, point: Point) -> SimulatorHIDEvent in
            .touch(direction: direction, x: point.x, y: point.y, edge: edge)
        }
        
        return .composite(traced(path, duration: stroke.duration, delta: delta, touch) + [touch(.up, path.end)])
    }
    
    static func drag(
        _ stroke: Stroke,
        delta: Double,
        hold: TimeInterval,
        edge: SimulatorHIDEdge = .none
    ) -> SimulatorHIDEvent {
        dragged(
            FingerPath(start: stroke.start, end: stroke.end),
            duration: stroke.duration,
            delta: delta,
            hold: hold
        ) { direction, point in
            .touch(direction: direction, x: point.x, y: point.y, edge: edge)
        }
    }
    
    /// Both fingers are at the same part of their ways at every moment, so the longer
    /// way sets the steps.
    static func twoFingerDrag(
        _ first: FingerPath,
        _ second: FingerPath,
        duration: TimeInterval,
        delta: Double,
        hold: TimeInterval
    ) -> SimulatorHIDEvent {
        let (longer, shorter) = first.length >= second.length ? (first, second) : (second, first)
        
        return dragged(longer, duration: duration, delta: delta, hold: hold) { direction, point in
            let progress = longer.progress(at: point)
            let other = shorter.point(at: progress)
            let (one, two) = first.length >= second.length ? (point, other) : (other, point)
            
            return .twoFingerTouch(
                direction: direction,
                finger1: CGPoint(x: one.x, y: one.y),
                finger2: CGPoint(x: two.x, y: two.y)
            )
        }
    }
    
    /// Each step from where the one before left the finger, which lifts right after the
    /// last. A rest before any move is a finger that has nothing to come to rest from, and
    /// one before another is reported where it is, since nothing is let go of there.
    static func steps(
        _ operation: GestureOperator,
        delta: Double,
        edge: SimulatorHIDEdge = .none
    ) -> SimulatorHIDEvent {
        let touch = { (direction: SimulatorHIDDirection, point: Point) -> SimulatorHIDEvent in
            .touch(direction: direction, x: point.x, y: point.y, edge: edge)
        }
        
        var events = [touch(.down, operation.path.start)]
        var end = operation.path.start
        var moved: FingerPath?
        let legs = operation.path.legs
        let lastMove = legs.lastIndex { path in path.start != path.end } ?? 0
        
        for (index, (path, step)) in zip(legs, operation.path.steps).enumerated() {
            if path.start != path.end {
                events += moves(path, duration: step.duration, delta: delta, touch)
                moved = path
            } else if let moved {
                events += index > lastMove
                    ? [.composite(rest(after: moved, for: step.duration, sway: sway, touch))]
                    : rest(after: moved, for: step.duration, sway: 0, touch)
            } else {
                events.append(.delay(step.duration))
            }
            
            end = path.end
        }
        
        return .composite(events + [touch(.up, end)])
    }
    
    /// The path traced a delta apart, then held at its end before the finger lifts, so the
    /// content goes as far as the path and no further.
    private static func dragged(
        _ path: FingerPath,
        duration: TimeInterval,
        delta: Double,
        hold: TimeInterval,
        _ touch: (SimulatorHIDDirection, Point) -> SimulatorHIDEvent
    ) -> SimulatorHIDEvent {
        .composite(
            traced(path, duration: duration, delta: delta, touch)
                + [.composite(rest(after: path, for: hold, sway: sway, touch)), touch(.up, path.end)]
        )
    }
    
    /// The finger held at the end of a path. A scroll view flings at the speed of the last
    /// move it read, and a touch reported where it already is reads as no move, so the held
    /// finger is reported a sway across the path and back, at the rate a screen samples
    /// touches, until it has come to rest. One before the finger lifts is an event of its
    /// own, so a move that took longer than it was to takes nothing from it.
    private static func rest(
        after path: FingerPath,
        for duration: TimeInterval,
        sway: Double,
        _ touch: (SimulatorHIDDirection, Point) -> SimulatorHIDEvent
    ) -> [SimulatorHIDEvent] {
        let settling = min(duration, GestureStep.settlingDuration)
        let samples = max(Int((settling * 60).rounded(.up)), 1)
        let across = path.across(by: sway)
        let settled = (0..<samples).flatMap { sample in
            let isAcross = (samples - sample) % 2 == 0
            
            return [
                SimulatorHIDEvent.delay(settling / Double(samples)),
                touch(.down, isAcross ? across : path.end)
            ]
        }
        
        return duration > settling ? settled + [.delay(duration - settling)] : settled
    }
    
    /// The finger put down at the start of a path and moved to its end.
    private static func traced(
        _ path: FingerPath,
        duration: TimeInterval,
        delta: Double,
        _ touch: (SimulatorHIDDirection, Point) -> SimulatorHIDEvent
    ) -> [SimulatorHIDEvent] {
        [touch(.down, path.start)] + moves(path, duration: duration, delta: delta, touch)
    }
    
    /// A finger that is down moved along a path over the duration, a delta at a time.
    private static func moves(
        _ path: FingerPath,
        duration: TimeInterval,
        delta: Double,
        _ touch: (SimulatorHIDDirection, Point) -> SimulatorHIDEvent
    ) -> [SimulatorHIDEvent] {
        let steps = max(Int((path.length / delta).rounded(.up)), 1)
        
        return (1...steps).flatMap { step in
            [
                SimulatorHIDEvent.delay(duration / Double(steps)),
                touch(.down, path.point(at: Double(step) / Double(steps)))
            ]
        }
    }
}
