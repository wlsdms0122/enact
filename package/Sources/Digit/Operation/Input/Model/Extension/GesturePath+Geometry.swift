//
//  GesturePath+Geometry.swift
//  Digit
//
//  Created by JSilver on 12/26/26.
//

import Foundation

extension GesturePath {
    /// The way of each step, one that goes nowhere for a rest.
    var legs: [FingerPath] {
        var point = start
        
        return steps.map { step in
            let start = point
            
            if case let .move(to, _) = step { point = to }
            
            return FingerPath(start: start, end: point)
        }
    }
    
    /// Whether it leaves the point it starts at.
    var moves: Bool { legs.contains { leg in leg.start != leg.end } }
}
