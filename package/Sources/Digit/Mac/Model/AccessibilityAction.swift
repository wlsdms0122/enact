//
//  AccessibilityAction.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

struct AccessibilityAction: Equatable {
    // MARK: - Property
    static let press = "AXPress"
    
    private static let words = [
        (name: press, word: "press"),
        (name: "AXShowMenu", word: "show-menu"),
        (name: "AXIncrement", word: "increment"),
        (name: "AXDecrement", word: "decrement"),
        (name: "AXConfirm", word: "confirm"),
        (name: "AXCancel", word: "cancel"),
        (name: "AXPick", word: "pick"),
        (name: "AXShowAlternateUI", word: "show-alternate-ui"),
        (name: "AXShowDefaultUI", word: "show-default-ui")
    ]
    
    /// What macOS takes it by.
    let name: String
    /// What Digit gives it as.
    let word: String
    
    // MARK: - Initializer
    // MARK: - Public
    /// The ones macOS has in the order of its words, then the application's own, no two by
    /// one word.
    static func offered(as names: [String]) -> [AccessibilityAction] {
        let known = words.filter { action in names.contains(action.name) }
            .map { action in AccessibilityAction(name: action.name, word: action.word) }
        let own = names.filter { name in !name.hasPrefix("AX") }
            .map { name in AccessibilityAction(name: name, word: word(ofOwn: name)) }
        var words: Set<String> = []
        
        return (known + own).filter { action in !action.word.isEmpty && words.insert(action.word).inserted }
    }
    
    // MARK: - Private
    /// macOS describes an application's own action over several lines, the first of which
    /// says its name.
    private static func word(ofOwn name: String) -> String {
        guard name.hasPrefix("Name:"), let line = name.split(separator: "\n").first else { return name }
        
        return String(line.dropFirst("Name:".count))
    }
}
