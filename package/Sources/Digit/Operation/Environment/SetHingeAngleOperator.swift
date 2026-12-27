//
//  SetHingeAngleOperator.swift
//  Digit
//
//  Created by JSilver on 12/24/26.
//

import Foundation

/// Has a device that folds turn its hinge to an angle, and returns once the
/// device has taken that, while it still turns. Which screen shows at an angle
/// is the device's to say, so none is waited for.
public struct SetHingeAngleOperator: Operator {
    // MARK: - Property
    public static let operation = Operation.setHingeAngle
    
    public let angle: HingeAngle
    
    // MARK: - Initializer
    public init(degrees: Double) throws { angle = try HingeAngle(degrees: degrees) }
    
    // MARK: - Public
    // MARK: - Private
}
