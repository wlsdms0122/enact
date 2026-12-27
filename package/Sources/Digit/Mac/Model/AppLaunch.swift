//
//  AppLaunch.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

struct AppLaunch: Sendable, Equatable {
    // MARK: - Property
    let arguments: [String]
    let environment: [String: String]
    let isActivating: Bool
    /// Whether a new process is started beside one that is running.
    let isNew: Bool
    
    // MARK: - Initializer
    // MARK: - Public
    // MARK: - Private
}
