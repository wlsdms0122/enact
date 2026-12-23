//
//  KeyboardLayout.swift
//  Digit
//
//  Created by JSilver on 8/16/26.
//

import Foundation

public struct KeyboardLayout {
    // MARK: - Property
    public static let returnKey: UInt32 = 40
    public static let escape: UInt32 = 41
    public static let delete: UInt32 = 42
    public static let tab: UInt32 = 43
    public static let space: UInt32 = 44
    public static let rightArrow: UInt32 = 79
    public static let leftArrow: UInt32 = 80
    public static let downArrow: UInt32 = 81
    public static let upArrow: UInt32 = 82
    public static let home: UInt32 = 74
    public static let pageUp: UInt32 = 75
    public static let end: UInt32 = 77
    public static let pageDown: UInt32 = 78
    public static let forwardDelete: UInt32 = 76
    static let letters: ClosedRange<UInt32> = 4...29
    
    public static let named: [String: UInt32] = [
        "return": returnKey, "enter": returnKey,
        "escape": escape, "esc": escape,
        "delete": delete, "backspace": delete,
        "tab": tab, "space": space,
        "right": rightArrow, "left": leftArrow, "down": downArrow, "up": upArrow,
        "home": home, "end": end, "page-up": pageUp, "page-down": pageDown,
        "forward-delete": forwardDelete,
        "f1": 58, "f2": 59, "f3": 60, "f4": 61, "f5": 62, "f6": 63,
        "f7": 64, "f8": 65, "f9": 66, "f10": 67, "f11": 68, "f12": 69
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
    
    // The one key a name says, for a key held by itself.
    func key(named name: String) throws -> UInt32 {
        if let code = Self.holding[name.lowercased()] { return code }
        
        guard let press = press(named: name) else {
            throw DigitError.noSuchKey(
                name: name,
                reason: "a key is a character of the US layout or one of "
                    + (Self.named.keys.sorted() + Self.holding.keys.sorted()).joined(separator: ", ")
            )
        }
        
        guard !press.shifted else {
            throw DigitError.noSuchKey(name: name, reason: "it takes shift, which is a key of its own")
        }
        
        return press.code
    }
    
    // The name of a key, its first where it has two.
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
