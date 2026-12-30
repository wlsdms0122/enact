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
        var words: Set<String> = []
        
        return (known(among: names) + own(among: names))
            .filter { action in !action.word.isEmpty && words.insert(action.word).inserted }
    }
    
    /// The one macOS has by a word, else each of the application's own of that name.
    static func named(_ word: String, among names: [String]) -> [AccessibilityAction] {
        let known = known(among: names).filter { action in action.word == word }
        
        return known.isEmpty ? own(among: names).filter { action in action.word == word } : known
    }
    
    // MARK: - Private
    private static func known(among names: [String]) -> [AccessibilityAction] {
        words.filter { action in names.contains(action.name) }
            .map { action in AccessibilityAction(name: action.name, word: action.word) }
    }
    
    private static func own(among names: [String]) -> [AccessibilityAction] {
        names.filter { name in !name.hasPrefix("AX") }
            .map { name in AccessibilityAction(name: name, word: word(ofOwn: name)) }
    }
    
    /// macOS describes an application's own action over several lines, the first of which
    /// says its name.
    private static func word(ofOwn name: String) -> String {
        guard name.hasPrefix("Name:"), let line = name.split(separator: "\n").first else { return name }
        
        return String(line.dropFirst("Name:".count))
    }
}
