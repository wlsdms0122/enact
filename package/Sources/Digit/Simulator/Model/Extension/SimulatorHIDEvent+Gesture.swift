//
//  SimulatorHIDEvent+Gesture.swift
//  Digit
//
//  Created by JSilver on 12/24/26.
//

import FBSimulatorControl
import Foundation

// The event each gesture is on a screen. A stroke whose path is the caller's comes from
// the edge it begins at, and every other touch from none.
extension SimulatorHIDEvent {
    private static let swipeDelta: Double = 10
    private static let dragDelta: Double = 1
    private static let dragHold: TimeInterval = 0.2
    
    static func gesture(_ operation: TapOperator, on screen: Screen) throws -> SimulatorHIDEvent {
        try screen.refuseOutside(operation.point)
        
        return .tapAt(x: operation.point.x, y: operation.point.y)
    }
    
    static func gesture(_ operation: LongPressOperator, on screen: Screen) throws -> SimulatorHIDEvent {
        try screen.refuseOutside(operation.point)
        
        return .tapAt(x: operation.point.x, y: operation.point.y, duration: operation.duration)
    }
    
    static func gesture(_ operation: SwipeOperator, on screen: Screen) -> SimulatorHIDEvent {
        .swipe(
            operation.stroke,
            delta: swipeDelta,
            edge: SimulatorHIDEdge(screen.edge(near: operation.stroke.start))
        )
    }
    
    static func gesture(_ operation: DragOperator, on screen: Screen) -> SimulatorHIDEvent {
        .drag(
            operation.stroke,
            delta: dragDelta,
            hold: dragHold,
            edge: SimulatorHIDEdge(screen.edge(near: operation.stroke.start))
        )
    }
    
    static func gesture(_ operation: TwoFingerDragOperator) -> SimulatorHIDEvent {
        .twoFingerDrag(
            operation.first,
            operation.second,
            duration: operation.duration,
            delta: dragDelta,
            hold: dragHold
        )
    }
    
    // Nil where the thumb is already where it is to go. The thumb is where it is,
    // whatever edge it is near.
    static func gesture(_ operation: MoveSliderOperator) throws -> SimulatorHIDEvent? {
        try operation.travel().map { stroke in .drag(stroke, delta: dragDelta, hold: dragHold) }
    }
}
