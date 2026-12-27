//
//  ReleaseInputOperator.swift
//  Digit
//
//  Created by JSilver on 12/23/26.
//

import Foundation

/// Lets go of every finger, key and button that phases left down. Nothing down is
/// nothing to do.
public struct ReleaseInputOperator: Operator {
    // MARK: - Property
    public static let operation = Operation.releaseInput
    
    // MARK: - Initializer
    public init() {}
    
    // MARK: - Public
    // MARK: - Private
}
