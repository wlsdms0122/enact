//
//  HingeAngle.swift
//  Digit
//
//  Created by JSilver on 12/24/26.
//

import Foundation

/// How far a device that folds is open: 0 degrees closed, 180 opened flat.
public struct HingeAngle: Sendable, Equatable, Encodable {
    // MARK: - Property
    public let degrees: Double
    
    // MARK: - Initializer
    public init(degrees: Double) throws {
        guard (0.0...180.0).contains(degrees) else {
            throw DigitError.outOfInterval(field: "angle", value: degrees, allowed: 0...180)
        }
        
        self.degrees = degrees
    }
    
    // MARK: - Public
    /// The number of its degrees.
    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        
        try container.encode(degrees)
    }
    
    // MARK: - Private
}
