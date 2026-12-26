//
//  ListMenuOperator.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

public struct ListMenuOperator: Operator {
    public typealias Result = [MenuItem]
    
    // MARK: - Property
    public static let operation = Operation.listMenu
    
    public let bundleID: String
    
    // MARK: - Initializer
    public init(bundleID: String) throws {
        self.bundleID = try BundleIdentifier(bundleID).text
    }
    
    // MARK: - Public
    // MARK: - Private
}
