//
//  FingerPath.swift
//  Digit
//
//  Created by JSilver on 12/23/26.
//

import Foundation

/// Where a finger goes down and where it lifts.
public struct FingerPath: Sendable, Equatable {
    // MARK: - Property
    public let start: Point
    public let end: Point
    
    // MARK: - Initializer
    public init(start: Point, end: Point) {
        self.start = start
        self.end = end
    }
    
    // MARK: - Public
    // MARK: - Private
}
