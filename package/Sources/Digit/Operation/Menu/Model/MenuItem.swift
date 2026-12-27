//
//  MenuItem.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

public struct MenuItem: Sendable, Equatable, Encodable {
    private enum CodingKeys: String, CodingKey {
        case path
        case isEnabled = "enabled"
        case mark
    }
    
    // MARK: - Property
    public let path: [String]
    public let isEnabled: Bool
    /// What it is marked with, as a check mark, nil for one with no mark.
    public let mark: String?
    
    // MARK: - Initializer
    // MARK: - Public
    // MARK: - Private
}
