//
//  LaunchAppOperator.swift
//  Digit
//
//  Created by JSilver on 8/16/26.
//

import Foundation

public struct LaunchAppOperator: Operator {
    public typealias Result = Int32
    
    // MARK: - Property
    public static let operation = Operation.launchApp
    
    public let bundleID: String
    public let arguments: [String]
    public let environment: [String: String]
    public let locale: String?
    public let language: String?
    
    /// What the process is given, the locale and the language it runs under after the caller's own.
    var launchArguments: [String] {
        arguments
            + (locale.map { locale in ["-AppleLocale", locale] } ?? [])
            + (language.map { language in ["-AppleLanguages", "(\(language))"] } ?? [])
    }
    
    // MARK: - Initializer
    public init(
        bundleID: String,
        arguments: [String] = [],
        environment: [String: String] = [:],
        locale: String? = nil,
        language: String? = nil
    ) throws {
        self.bundleID = try BundleIdentifier(bundleID).text
        self.arguments = arguments
        self.environment = environment
        self.locale = locale
        self.language = language
    }
    
    // MARK: - Public
    // MARK: - Private
}
