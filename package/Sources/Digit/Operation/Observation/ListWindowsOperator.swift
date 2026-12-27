//
//  ListWindowsOperator.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

public struct ListWindowsOperator: Operator {
    public typealias Result = [Window]
    
    // MARK: - Property
    public static let operation = Operation.listWindows
    
    /// Nil for the windows of every application.
    public let bundleID: String?
    
    // MARK: - Initializer
    public init(bundleID: String? = nil) throws {
        self.bundleID = try bundleID.map { bundleID in try BundleIdentifier(bundleID).text }
    }
    
    // MARK: - Public
    // MARK: - Private
}
