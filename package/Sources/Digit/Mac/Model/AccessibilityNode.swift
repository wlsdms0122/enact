//
//  AccessibilityNode.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

/// An element as macOS gives it, in the words of macOS.
struct AccessibilityNode: Sendable {
    // MARK: - Property
    let role: String?
    let subrole: String?
    let identifier: String?
    let title: String?
    let description: String?
    let value: String?
    let frame: Element.Frame?
    let isEnabled: Bool
    // Each of these is nil where the element does not have it.
    let isSelected: Bool?
    let isExpanded: Bool?
    let placeholder: String?
    let help: String?
    let mark: String?
    let actions: [String]
    let children: [AccessibilityNode]
    // Has the element do one of its actions.
    let perform: @Sendable (String) throws -> Void
    
    // MARK: - Initializer
    // MARK: - Public
    // MARK: - Private
}
