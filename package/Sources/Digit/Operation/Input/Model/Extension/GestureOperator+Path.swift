//
//  GestureOperator+Path.swift
//  Digit
//
//  Created by JSilver on 12/24/26.
//

import Foundation

extension GestureOperator {
    // The way of each step, one that goes nowhere for a rest.
    var paths: [FingerPath] {
        var point = start
        
        return steps.map { step in
            let start = point
            
            if case let .move(to, _) = step { point = to }
            
            return FingerPath(start: start, end: point)
        }
    }
    
    // Whether the finger leaves the point it goes down at.
    var moves: Bool { paths.contains { path in path.start != path.end } }
}
