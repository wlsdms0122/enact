//
//  PinchAction.swift
//  EnactWarp
//
//  Created by JSilver on 12/23/26.
//

import Digit
import Foundation
import Warp

/// Spreads or closes two fingers over a snapshot, along the horizontal line through
/// the middle of the part of it the screen shows, so the distance between them ends
/// scale times what it began as. The greater distance is as far as a stroke reaches.
struct PinchAction: EnactAction {
    enum Parameters: Int, ParameterSet {
        case on
        case scale
        case duration
        
        // MARK: - Property
        var declared: Parameter {
            switch self {
            case .on:
                Parameter(name: "on")
            
            case .scale:
                Parameter(name: "scale")
            
            case .duration:
                Parameter(name: "duration")
            }
        }
        
        // MARK: - Initializer
        // MARK: - Public
        // MARK: - Private
    }
    
    // MARK: - Property
    static let operations: Set<Digit.Operation> = [.describeScreen, .twoFingerDrag]
    
    // MARK: - Initializer
    // MARK: - Public
    func act(_ invocation: Invocation<Self>, in environment: EnactEnvironment) async throws -> Warp.Value {
        let snapshot = try invocation.snapshot(.on)
        let scale = try invocation.double(.scale)
        
        guard scale.isFinite, scale > 0, scale != 1 else {
            throw StepFailure(.argumentRefused, "scale is \(scale), and a pinch is by a number above 0 other than 1")
        }
        
        let screen = try await environment.device.run(DescribeScreenOperator())
        
        guard let shown = screen.visible(snapshot.frame) else {
            throw StepFailure(.referenceUnfit, "\(snapshot.named) is off the screen, so there is nothing of it to pinch")
        }
        
        let reach = shown.width * Direction.reach / 2
        let (start, end) = scale > 1 ? (reach / scale, reach) : (reach, reach * scale)
        let middle = shown.center
        
        try await environment.device.run(
            TwoFingerDragOperator(
                FingerPath(start: Point(x: middle.x - start, y: middle.y), end: Point(x: middle.x - end, y: middle.y)),
                FingerPath(start: Point(x: middle.x + start, y: middle.y), end: Point(x: middle.x + end, y: middle.y)),
                duration: try invocation.double(.duration)
            )
        )
        
        return .null
    }
    
    // MARK: - Private
}
