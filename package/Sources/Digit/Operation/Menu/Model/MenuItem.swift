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
    }
    
    // MARK: - Property
    public let path: [String]
    public let isEnabled: Bool
    
    // MARK: - Initializer
    // MARK: - Public
    // MARK: - Private
}
