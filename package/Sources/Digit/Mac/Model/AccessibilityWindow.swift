//
//  AccessibilityWindow.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

struct AccessibilityWindow: Sendable {
    // MARK: - Property
    // Nil where macOS does not tell it.
    let number: Int?
    let title: String?
    let frame: Element.Frame?
    let isMinimized: Bool
    // Whether it is the key window of its application, in front or not.
    let isKey: Bool
    // Reads what is inside the window.
    let elements: @Sendable () throws -> [AccessibilityNode]
    // Reads whether a sheet is on it, which is far cheaper than what is inside.
    let hasSheet: @Sendable () throws -> Bool
    
    // MARK: - Initializer
    // MARK: - Public
    // MARK: - Private
}
