//
//  AccessibilityState.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import ApplicationServices
import Foundation

/// What only some elements have, nil for one that does not.
struct AccessibilityState {
    // MARK: - Property
    static let attributes = [
        kAXSelectedAttribute, kAXExpandedAttribute, kAXDisclosingAttribute, kAXPlaceholderValueAttribute,
        kAXHelpAttribute, kAXMenuItemMarkCharAttribute
    ]
    
    let isSelected: Bool?
    let isExpanded: Bool?
    let placeholder: AnyObject?
    let help: AnyObject?
    let mark: AnyObject?
    
    // MARK: - Initializer
    /// An element can answer 0 for what it does not have, so an answer counts only where the
    /// attribute is among its own. Which are is another request to its application, made only
    /// for an element that answered any.
    init(_ answers: [String: AnyObject], of role: String?, own: () -> [String], canSet: (String) -> Bool) {
        let names = answers.isEmpty ? [] : own()
        let held = answers.filter { name, _ in names.contains(name) }
        
        self.isSelected = held[kAXSelectedAttribute] as? Bool
        self.placeholder = held[kAXPlaceholderValueAttribute]
        self.help = held[kAXHelpAttribute]
        self.mark = held[kAXMenuItemMarkCharAttribute]
        self.isExpanded = held[kAXExpandedAttribute] as? Bool ?? (held[kAXDisclosingAttribute] as? Bool).flatMap { isOpen in
            // A row that opens nothing answers as a closed one does, and only the closed one
            // can be set.
            !isOpen && role == kAXRowRole && !canSet(kAXDisclosingAttribute) ? nil : isOpen
        }
    }
    
    // MARK: - Public
    // MARK: - Private
}
