//
//  Screen.swift
//  Digit
//
//  Created by JSilver on 8/16/26.
//

import Foundation

public struct Screen: Sendable, Codable, Equatable {
    // MARK: - Property
    // How near an edge a finger that is to move goes down to come from beyond it.
    // It takes in the bar the system draws at the bottom edge.
    public static let edgeReach: Double = 20
    
    public let width: Double
    public let height: Double
    
    // MARK: - Initializer
    public init(width: Double, height: Double) throws {
        guard width > 0 else { throw DigitError.notPositive(field: "width", value: width) }
        guard height > 0 else { throw DigitError.notPositive(field: "height", value: height) }
        
        self.width = width
        self.height = height
    }
    
    // MARK: - Public
    // The edge a finger that goes down at a point and is to move comes from, nil
    // for one that goes down clear of them all. Of two edges it is the nearer, and
    // the top or the bottom of two as near.
    func edge(near point: Point) -> ScreenEdge? {
        let distances: [(edge: ScreenEdge, distance: Double)] = [
            (.top, point.y),
            (.bottom, height - point.y),
            (.left, point.x),
            (.right, width - point.x)
        ]
        
        return distances
            .filter { _, distance in distance <= Self.edgeReach }
            .min { one, other in one.distance < other.distance }?
            .edge
    }
    
    // MARK: - Private
}
