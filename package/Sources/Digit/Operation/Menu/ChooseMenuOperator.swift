//
//  ChooseMenuOperator.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

public struct ChooseMenuOperator: Operator {
    // MARK: - Property
    public static let operation = Operation.chooseMenu
    
    public let bundleID: String
    /// The titles that lead to the item, from the menu in the menu bar.
    public let path: [String]
    
    // MARK: - Initializer
    public init(bundleID: String, path: [String]) throws {
        guard !path.isEmpty else { throw DigitError.tooFew(field: "titles", count: 0, least: 1) }
        
        self.bundleID = try BundleIdentifier(bundleID).text
        self.path = path
    }
    
    // MARK: - Public
    // MARK: - Private
}
