//
//  PointPath.swift
//  EnactWarp
//
//  Created by JSilver on 12/26/26.
//

import Digit
import Foundation
import Warp

/// The way through points in turn, each in fractions of what they are points of.
struct PointPath {
    // MARK: - Property
    /// An application reads a touch once for each frame it draws, so a corner passed
    /// between two frames is cut. Two frames of a screen drawn 60 times a second.
    private static let cornerRest: Double = 1.0 / 30
    
    private let fractions: [Point]
    
    // MARK: - Initializer
    init(_ fractions: [Point]) throws {
        guard fractions.count >= 2 else {
            throw StepFailure(.argumentRefused, "points holds \(fractions.count), and a path goes through at least 2")
        }
        
        self.fractions = fractions
    }
    
    // MARK: - Public
    func start(on screen: Screen) -> Point { screen.point(at: fractions[0]) }
    
    /// At one speed, with a rest at each point it passes. The rests are part of the duration
    /// and take at most half of it, so many points close together, which a curve is, are
    /// gone through in the time given.
    func steps(on screen: Screen, over duration: Double) throws -> [GestureStep] {
        let points = fractions.map(screen.point)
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
        
        return legs.enumerated().flatMap { index, leg in
            [
                leg.length > 0 ? GestureStep.move(to: leg.end, duration: moving * leg.length / length) : nil,
                index < legs.count - 1 ? .rest(duration: rest) : nil
            ].compactMap { step in step }
        }
    }
    
    // MARK: - Private
}
