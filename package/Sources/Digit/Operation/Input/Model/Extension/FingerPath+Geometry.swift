//
//  FingerPath+Geometry.swift
//  Digit
//
//  Created by JSilver on 12/23/26.
//

import Foundation

extension FingerPath {
    /// The longest way a finger goes, in points. It is past any screen and beyond its
    /// edges, and a path is sent a point at a time.
    static let longest: Double = 10_000
    
    var length: Double { hypot(end.x - start.x, end.y - start.y) }
    
    func refuseTooLong() throws {
        guard length <= Self.longest else {
            throw DigitError.outOfInterval(field: "distance between the ends", value: length, allowed: 0...Self.longest)
        }
    }
    
    /// The point a part of the way along, from 0 at the start to 1 at the end.
    func point(at progress: Double) -> Point {
        Point(x: start.x + (end.x - start.x) * progress, y: start.y + (end.y - start.y) * progress)
    }
    
    /// How far along a point is, 0 for a path that goes nowhere. A point beside the
    /// path is as far as the one of the path it is beside.
    func progress(at point: Point) -> Double {
        guard length > 0 else { return 0 }
        
        return ((point.x - start.x) * (end.x - start.x) + (point.y - start.y) * (end.y - start.y)) / (length * length)
    }
    
    /// The point beside the end, a distance across the path.
    func across(by distance: Double) -> Point {
        guard length > 0 else { return end }
        
        return Point(
            x: end.x - (end.y - start.y) / length * distance,
            y: end.y + (end.x - start.x) / length * distance
        )
    }
}
