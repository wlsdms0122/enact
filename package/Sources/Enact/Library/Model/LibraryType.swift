//
//  LibraryType.swift
//  Enact
//
//  Created by JSilver on 12/28/26.
//

import Foundation

public struct LibraryType: Sendable, Equatable, Encodable {
    public struct Case: Sendable, Equatable, Encodable {
        private enum CodingKeys: String, CodingKey {
            case name
            case fields
        }
        
        // MARK: - Property
        public let name: String
        public let fields: [LibraryField]
        
        // MARK: - Initializer
        // MARK: - Public
        public func encode(to encoder: any Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            
            try container.encode(name, forKey: .name)
            if !fields.isEmpty { try container.encode(fields, forKey: .fields) }
        }
        
        // MARK: - Private
    }
    
    public enum Shape: Sendable, Equatable {
        case fields([LibraryField])
        case cases([Case])
    }
    
    private enum CodingKeys: String, CodingKey {
        case name
        case fields
        case cases
    }
    
    // MARK: - Property
    public let name: String
    public let shape: Shape
    
    // MARK: - Initializer
    // MARK: - Public
    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(name, forKey: .name)
        
        switch shape {
        case let .fields(fields):
            try container.encode(fields, forKey: .fields)
        
        case let .cases(cases):
            try container.encode(cases, forKey: .cases)
        }
    }
    
    // MARK: - Private
}
