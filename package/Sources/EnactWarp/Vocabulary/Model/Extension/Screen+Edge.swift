//
//  Screen+Edge.swift
//  EnactWarp
//
//  Created by JSilver on 12/23/26.
//

import Digit
import Foundation

extension Screen {
    // A stroke shorter than this can read as a press.
    static let shortestStroke = 10.0
    
    // A path that moves content, begun clear of an edge it runs away from, as one
    // that begins at the edge is the system's. Nil where too little of it is left.
    func clear(_ path: FingerPath) -> FingerPath? {
        let start = Point(
            x: clear(path.start.x, toward: path.end.x, across: width),
            y: clear(path.start.y, toward: path.end.y, across: height)
        )
        
        guard start != path.start else { return path }
        
        let left = (path.end.x - start.x) * (path.end.x - path.start.x) + (path.end.y - start.y) * (path.end.y - path.start.y)
        
        guard left > 0, hypot(path.end.x - start.x, path.end.y - start.y) >= Self.shortestStroke else { return nil }
        
        return FingerPath(start: start, end: path.end)
    }
    
    private func clear(_ start: Double, toward end: Double, across length: Double) -> Double {
        let nearest = Self.edgeReach + 1
        
        if end > start { return max(start, nearest) }
        if end < start { return min(start, length - nearest) }
        
        return start
    }
}
