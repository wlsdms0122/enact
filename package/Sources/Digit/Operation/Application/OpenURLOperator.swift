//
//  OpenURLOperator.swift
//  Digit
//
//  Created by JSilver on 8/16/26.
//

import Foundation

public struct OpenURLOperator: Operator {
    // MARK: - Property
    public static let operation = Operation.openURL
    
    public let url: URL
    
    // MARK: - Initializer
    public init(_ url: URL) throws {
        try self.init(url.absoluteString)
    }
    
    /// A text with no scheme reads as a URL relative to another, which names nothing to open.
    public init(_ text: String) throws {
        guard let url = URL(string: text), url.scheme?.isEmpty == false else { throw DigitError.notURL(text) }
        
        self.url = url
    }
    
    // MARK: - Public
    // MARK: - Private
}
