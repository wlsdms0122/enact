//
//  KeyboardLayout.swift
//  Digit
//
//  Created by JSilver on 8/16/26.
//

import Foundation

public struct KeyboardLayout {
    // MARK: - Property
    // The names of the keys a press takes, beside the characters.
    public static var names: [String] { named.keys.sorted() }
    
    static let returnKey: UInt32 = 40
    static let escape: UInt32 = 41
    static let delete: UInt32 = 42
    static let tab: UInt32 = 43
    static let space: UInt32 = 44
    static let rightArrow: UInt32 = 79
    static let leftArrow: UInt32 = 80
    static let downArrow: UInt32 = 81
    static let upArrow: UInt32 = 82
    static let home: UInt32 = 74
    static let pageUp: UInt32 = 75
    static let end: UInt32 = 77
    static let pageDown: UInt32 = 78
    static let forwardDelete: UInt32 = 76
    static let letters: ClosedRange<UInt32> = 4...29
    
    static let named: [String: UInt32] = [
        "return": returnKey, "enter": returnKey,
        "escape": escape, "esc": escape,
        "delete": delete, "backspace": delete,
        "tab": tab, "space": space,
        "right": rightArrow, "left": leftArrow, "down": downArrow, "up": upArrow,
        "home": home, "end": end, "page-up": pageUp, "page-down": pageDown,
        "forward-delete": forwardDelete,
        "f1": 58, "f2": 59, "f3": 60, "f4": 61, "f5": 62, "f6": 63,
        "f7": 64, "f8": 65, "f9": 66, "f10": 67, "f11": 68, "f12": 69,
        "f13": 104, "f14": 105, "f15": 106, "f16": 107, "f17": 108, "f18": 109,
        "f19": 110, "f20": 111, "f21": 112, "f22": 113, "f23": 114, "f24": 115,
        "caps-lock": 57, "print-screen": 70, "scroll-lock": 71, "pause": 72, "insert": 73,
        "num-lock": 83, "numpad-divide": 84, "numpad-multiply": 85, "numpad-subtract": 86, "numpad-add": 87,
        "numpad-enter": 88, "numpad-1": 89, "numpad-2": 90, "numpad-3": 91, "numpad-4": 92, "numpad-5": 93,
        "numpad-6": 94, "numpad-7": 95, "numpad-8": 96, "numpad-9": 97, "numpad-0": 98, "numpad-decimal": 99,
        "numpad-equal": 103, "numpad-comma": 133,
        "numpad-paren-left": 182, "numpad-paren-right": 183, "numpad-backspace": 187,
        "numpad-memory-store": 208, "numpad-memory-recall": 209, "numpad-memory-clear": 210,
        "numpad-memory-add": 211, "numpad-memory-subtract": 212, "numpad-clear": 216, "numpad-clear-entry": 217,
        "intl-hash": 50, "intl-backslash": 100, "intl-ro": 135, "intl-yen": 137,
        "kana-mode": 136, "convert": 138, "non-convert": 139,
        "lang-1": 144, "lang-2": 145, "lang-3": 146, "lang-4": 147, "lang-5": 148,
        "context-menu": 101, "power": 102, "open": 116, "help": 117, "select": 119,
        "again": 121, "undo": 122, "cut": 123, "copy": 124, "paste": 125, "find": 126,
        "abort": 155, "props": 163,
        "volume-mute": 127, "volume-up": 128, "volume-down": 129
    ]
    
    // The keys held for another, the ones on the right named for their side.
    private static let holding: [String: UInt32] = Dictionary(
        uniqueKeysWithValues: Modifier.allCases.flatMap { modifier in
            [(modifier.rawValue, modifier.code), ("right-\(modifier.rawValue)", modifier.code + rightOffset)]
        }
    )
    private static let rightOffset: UInt32 = 4
    
    private static let unshifted: [Character: UInt32] = [
        " ": space, "\t": tab, "\n": returnKey,
        "-": 45, "=": 46, "[": 47, "]": 48, "\\": 49,
        ";": 51, "'": 52, "`": 53, ",": 54, ".": 55, "/": 56
    ]
    
    private static let shiftedSymbols: [Character: UInt32] = [
        "!": 30, "@": 31, "#": 32, "$": 33, "%": 34,
        "^": 35, "&": 36, "*": 37, "(": 38, ")": 39,
        "_": 45, "+": 46, "{": 47, "}": 48, "|": 49,
        ":": 51, "\"": 52, "~": 53, "<": 54, ">": 55, "?": 56
    ]
    
    // MARK: - Initializer
    public init() {}
    
    // MARK: - Public
    public func press(for character: Character) -> KeyPress? {
        if character.isLetter,
            character.isASCII,
            let lower = character.lowercased().first,
            let ascii = lower.asciiValue {
            return KeyPress(code: Self.letters.lowerBound + UInt32(ascii - 97), shifted: character.isUppercase)
        }
        
        if character.isNumber, character.isASCII, let ascii = character.asciiValue {
            return KeyPress(code: character == "0" ? 39 : UInt32(ascii - 49) + 30)
        }
        
        if let code = Self.unshifted[character] { return KeyPress(code: code) }
        if let code = Self.shiftedSymbols[character] { return KeyPress(code: code, shifted: true) }
        
        return nil
    }
    
    public func press(named name: String) -> KeyPress? {
        if let code = Self.named[name.lowercased()] { return KeyPress(code: code) }
        if name.count == 1, let character = name.first { return press(for: character) }
        
        return nil
    }
    
    /// The press a name says, refused with the names there are, `others` among them.
    func knownPress(named name: String, orOneOf others: [String] = []) throws -> KeyPress {
        guard let press = press(named: name) else {
            throw DigitError.noSuchKey(
                name: name,
                reason: "a key is a character of the US layout or one of "
                    + (Self.names + others).joined(separator: ", ")
            )
        }
        
        return press
    }
    
    /// The one key a name says, for a key held by itself.
    func key(named name: String) throws -> UInt32 {
        if let code = Self.holding[name.lowercased()] { return code }
        
        let press = try knownPress(named: name, orOneOf: Self.holding.keys.sorted())
        
        guard !press.shifted else {
            throw DigitError.noSuchKey(name: name, reason: "it takes shift, which is a key of its own")
        }
        
        return press.code
    }
    
    /// The name of a key, its first where it has two.
    func name(of code: UInt32) -> String {
        if let held = Self.holding.first(where: { _, held in held == code }) { return held.key }
        
        let synonyms: Set<String> = ["enter", "esc", "backspace"]
        
        if let named = Self.named.first(where: { name, named in named == code && !synonyms.contains(name) }) { return named.key }
        
        return (Array("abcdefghijklmnopqrstuvwxyz1234567890") + Self.unshifted.keys)
            .first { character in press(for: character)?.code == code }
            .map(String.init) ?? "\(code)"
    }
    
    // MARK: - Private
}
