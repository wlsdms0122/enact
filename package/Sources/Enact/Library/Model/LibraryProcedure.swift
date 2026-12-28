//
//  LibraryProcedure.swift
//  Enact
//
//  Created by JSilver on 12/28/26.
//

import Foundation

public struct LibraryProcedure: Sendable, Equatable, Encodable {
    private enum CodingKeys: String, CodingKey {
        case name
        case description
        case const
        case isolated
        case parameters
        case returns
        case failing
    }
    
    // MARK: - Property
    public let name: String
    public let description: String
    public let isConst: Bool
    public let isIsolated: Bool
    public let parameters: [LibraryParameter]
    /// Nil where it returns nothing.
    public let returns: String?
    public let failing: LibraryFailing
    
    // MARK: - Initializer
    // MARK: - Public
    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(name, forKey: .name)
        try container.encode(description, forKey: .description)
        if isConst { try container.encode(true, forKey: .const) }
        if isIsolated { try container.encode(true, forKey: .isolated) }
        try container.encode(parameters, forKey: .parameters)
        try container.encodeIfPresent(returns, forKey: .returns)
        try container.encode(failing, forKey: .failing)
    }
    
    // MARK: - Private
}
