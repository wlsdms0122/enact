//
//  TouchOperator.swift
//  Digit
//
//  Created by JSilver on 12/23/26.
//

import Foundation

/// One phase of a touch of one finger, or of two where it has a second point.
/// What a down leaves on the screen stays there until its up, or until
/// `ReleaseInputOperator`.
public struct TouchOperator: Operator {
    // MARK: - Property
    public static let operation = Operation.touch
    
    public let phase: TouchPhase
    public let point: Point
    public let secondPoint: Point?
    
    // MARK: - Initializer
    public init(_ phase: TouchPhase, at point: Point, and secondPoint: Point? = nil) {
        self.phase = phase
        self.point = point
        self.secondPoint = secondPoint
    }
    
    // MARK: - Public
    // MARK: - Private
}
