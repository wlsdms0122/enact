//
//  ActivateAppOperator.swift
//  Digit
//
//  Created by JSilver on 12/23/26.
//

import Foundation

/// Brings an application to the front, launching it where it is not running.
public struct ActivateAppOperator: Operator {
    public typealias Result = Int32
    
    // MARK: - Property
    public static let operation = Operation.activateApp
    
    public let bundleID: String
    
    // MARK: - Initializer
    public init(bundleID: String) throws {
        self.bundleID = try BundleIdentifier(bundleID).text
    }
    
    // MARK: - Public
    // MARK: - Private
}
