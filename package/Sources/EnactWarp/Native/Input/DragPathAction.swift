//
//  DragPathAction.swift
//  EnactWarp
//
//  Created by JSilver on 12/24/26.
//

import Digit
import Foundation
import Warp

// Drags through every point in turn at one speed, and lets go at rest.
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
    
    // An application reads a touch once for each frame it draws, so a corner passed
    // between two frames is cut. Two frames of a screen drawn 60 times a second.
    private static let cornerRest: Double = 1.0 / 30
    
    // MARK: - Initializer
    // MARK: - Public
    func act(_ invocation: Invocation<Self>, in environment: EnactEnvironment) async throws -> Warp.Value {
        let fractions = try invocation.points(.points)
        let duration = try invocation.seconds(.duration)
        
        guard fractions.count >= 2 else {
            throw StepFailure(.argumentRefused, "points holds \(fractions.count), and a path goes through at least 2")
        }
        
        let screen = try await environment.device.run(DescribeScreenOperator())
        let points = fractions.map(screen.point)
        
        try await environment.device.run(
            GestureOperator(from: points[0], steps: try steps(through: points, over: duration))
        )
        
        return .null
    }
    
    // MARK: - Private
    // The rests are part of the duration and take at most half of it, so many points close
    // together, which a curve is, are gone through in the time given.
    private func steps(through points: [Point], over duration: Double) throws -> [GestureStep] {
        let legs = zip(points, points.dropFirst()).map { start, end in
            (end: end, length: hypot(end.x - start.x, end.y - start.y))
        }
        
        let length = legs.reduce(0) { total, leg in total + leg.length }
        
        guard length > 0 else {
            throw StepFailure(.argumentRefused, "points are all one point, and a path goes somewhere")
        }
        
        let corners = Double(points.count - 2)
        let rest = corners > 0 ? min(Self.cornerRest, duration / 2 / corners) : 0
        let moving = duration - rest * corners
        
        let steps = legs.enumerated().flatMap { index, leg in
            [
                leg.length > 0 ? GestureStep.move(to: leg.end, duration: moving * leg.length / length) : nil,
                index < legs.count - 1 ? .rest(duration: rest) : nil
            ].compactMap { step in step }
        }
        
        return steps + [.rest(duration: GestureStep.settlingDuration)]
    }
}
