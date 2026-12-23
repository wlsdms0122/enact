//
//  TerminateAppOperator.swift
//  Digit
//
//  Created by JSilver on 8/16/26.
//

import Foundation

public struct TerminateAppOperator: Operator {
    // MARK: - Property
    public static let operation = Operation.terminateApp
    
    public let bundleID: String
    
    // MARK: - Initializer
    public init(bundleID: String) throws {
        self.bundleID = try BundleIdentifier(bundleID).text
    }
    
    // MARK: - Public
    // MARK: - Private
}
