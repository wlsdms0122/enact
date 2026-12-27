//
//  DragPathAction.swift
//  EnactWarp
//
//  Created by JSilver on 12/24/26.
//

import Digit
import Foundation
import Warp

/// Drags through every point in turn at one speed, and lets go at rest.
struct DragPathAction: EnactAction {
    enum Parameters: Int, ParameterSet {
        case points
        case duration
        
        // MARK: - Property
        var declared: Parameter {
            switch self {
            case .points:
                Parameter(name: "points")
            
            case .duration:
                Parameter(name: "duration")
            }
        }
        
        // MARK: - Initializer
        // MARK: - Public
        // MARK: - Private
    }
    
    // MARK: - Property
    static let operations: Set<Digit.Operation> = [.describeScreen, .gesture]
    
    // MARK: - Initializer
    // MARK: - Public
    func act(_ invocation: Invocation<Self>, in environment: EnactEnvironment) async throws -> Warp.Value {
        let path = try PointPath(invocation.points(.points))
        let duration = try invocation.seconds(.duration)
        let screen = try await environment.device.run(DescribeScreenOperator())
        
        try await environment.device.run(
            GestureOperator(
                from: path.start(on: screen),
                steps: path.steps(on: screen, over: duration) + [.rest(duration: GestureStep.settlingDuration)]
            )
        )
        
        return .null
    }
    
    // MARK: - Private
}
