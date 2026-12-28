//
//  LibraryFailing.swift
//  Enact
//
//  Created by JSilver on 12/28/26.
//

import Foundation

/// What a procedure declares it can fail with.
public enum LibraryFailing: Sendable, Equatable, Encodable {
    case kinds([String])
    case anything
    
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Public
    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        
        switch self {
        case let .kinds(kinds):
            try container.encode(kinds)
        
        case .anything:
            try container.encode("anything")
        }
    }
    
    // MARK: - Private
}
