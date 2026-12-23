//
//  SimulatorHIDEvent+Stroke.swift
//  Digit
//
//  Created by JSilver on 8/16/26.
//

import Foundation
import FBSimulatorControl

extension SimulatorHIDEvent {
    // The finger lifts right after its last move, so content that scrolls goes on.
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
    
    // Both fingers are at the same part of their ways at every moment, so the longer
    // way sets the steps.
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
    
    // The path traced a delta apart, then held at its end before the finger lifts. A
    // scroll view flings at the speed of the last move it read, and a touch reported
    // where it already is reads as no move, so the held finger is reported half a
    // point across the path and back, at the rate a screen samples touches. It lifts
    // at rest, and the content goes as far as the path and no further.
    private static func dragged(
        _ path: FingerPath,
        duration: TimeInterval,
        delta: Double,
        hold: TimeInterval,
        _ touch: (SimulatorHIDDirection, Point) -> SimulatorHIDEvent
    ) -> SimulatorHIDEvent {
        let samples = max(Int((hold * 60).rounded(.up)), 1)
        let across = path.across(by: 0.5)
        let rest = (0..<samples).flatMap { sample in
            let isAcross = (samples - sample) % 2 == 0
            
            return [
                SimulatorHIDEvent.delay(hold / Double(samples)),
                touch(.down, isAcross ? across : path.end)
            ]
        }
        
        return .composite(traced(path, duration: duration, delta: delta, touch) + rest + [touch(.up, path.end)])
    }
    
    // The finger put down at the start of a path and moved to its end over the duration,
    // a delta at a time.
    private static func traced(
        _ path: FingerPath,
        duration: TimeInterval,
        delta: Double,
        _ touch: (SimulatorHIDDirection, Point) -> SimulatorHIDEvent
    ) -> [SimulatorHIDEvent] {
        let steps = max(Int((path.length / delta).rounded(.up)), 1)
        let moves = (1...steps).flatMap { step in
            [
                SimulatorHIDEvent.delay(duration / Double(steps)),
                touch(.down, path.point(at: Double(step) / Double(steps)))
            ]
        }
        
        return [touch(.down, path.start)] + moves
    }
}
