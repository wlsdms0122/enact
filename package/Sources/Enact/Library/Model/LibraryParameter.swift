//
//  LibraryParameter.swift
//  Enact
//
//  Created by JSilver on 12/28/26.
//

import Foundation

public struct LibraryParameter: Sendable, Equatable, Encodable {
    // MARK: - Property
    public let name: String
    public let type: String
    /// As the library writes it, and nil where a call has to give the argument.
    public let `default`: String?
    public let hint: String?
    
    // MARK: - Initializer
    // MARK: - Public
    // MARK: - Private
}
