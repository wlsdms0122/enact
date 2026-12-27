//
//  MacKeyboard.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Carbon.HIToolbox
import Foundation

/// The keys of a Mac, by the number macOS has for each.
struct MacKeyboard {
    // MARK: - Property
    let returnKey = UInt16(kVK_Return)
    let tab = UInt16(kVK_Tab)
    
    /// By the names a key is pressed by.
    private static let codes: [String: Int] = [
        "a": kVK_ANSI_A, "b": kVK_ANSI_B, "c": kVK_ANSI_C, "d": kVK_ANSI_D, "e": kVK_ANSI_E, "f": kVK_ANSI_F,
        "g": kVK_ANSI_G, "h": kVK_ANSI_H, "i": kVK_ANSI_I, "j": kVK_ANSI_J, "k": kVK_ANSI_K, "l": kVK_ANSI_L,
        "m": kVK_ANSI_M, "n": kVK_ANSI_N, "o": kVK_ANSI_O, "p": kVK_ANSI_P, "q": kVK_ANSI_Q, "r": kVK_ANSI_R,
        "s": kVK_ANSI_S, "t": kVK_ANSI_T, "u": kVK_ANSI_U, "v": kVK_ANSI_V, "w": kVK_ANSI_W, "x": kVK_ANSI_X,
        "y": kVK_ANSI_Y, "z": kVK_ANSI_Z,
        "0": kVK_ANSI_0, "1": kVK_ANSI_1, "2": kVK_ANSI_2, "3": kVK_ANSI_3, "4": kVK_ANSI_4,
        "5": kVK_ANSI_5, "6": kVK_ANSI_6, "7": kVK_ANSI_7, "8": kVK_ANSI_8, "9": kVK_ANSI_9,
        "-": kVK_ANSI_Minus, "=": kVK_ANSI_Equal, "[": kVK_ANSI_LeftBracket, "]": kVK_ANSI_RightBracket,
        "\\": kVK_ANSI_Backslash, ";": kVK_ANSI_Semicolon, "'": kVK_ANSI_Quote, "`": kVK_ANSI_Grave,
        ",": kVK_ANSI_Comma, ".": kVK_ANSI_Period, "/": kVK_ANSI_Slash,
        "space": kVK_Space, "intl-backslash": kVK_ISO_Section, "intl-ro": kVK_JIS_Underscore, "intl-yen": kVK_JIS_Yen,
        "return": kVK_Return, "escape": kVK_Escape, "delete": kVK_Delete, "forward-delete": kVK_ForwardDelete,
        "tab": kVK_Tab, "up": kVK_UpArrow, "down": kVK_DownArrow, "left": kVK_LeftArrow, "right": kVK_RightArrow,
        "home": kVK_Home, "end": kVK_End, "page-up": kVK_PageUp, "page-down": kVK_PageDown,
        "f1": kVK_F1, "f2": kVK_F2, "f3": kVK_F3, "f4": kVK_F4, "f5": kVK_F5, "f6": kVK_F6, "f7": kVK_F7,
        "f8": kVK_F8, "f9": kVK_F9, "f10": kVK_F10, "f11": kVK_F11, "f12": kVK_F12, "f13": kVK_F13,
        "f14": kVK_F14, "f15": kVK_F15, "f16": kVK_F16, "f17": kVK_F17, "f18": kVK_F18, "f19": kVK_F19,
        "f20": kVK_F20, "help": kVK_Help, "context-menu": kVK_ContextualMenu,
        "numpad-0": kVK_ANSI_Keypad0, "numpad-1": kVK_ANSI_Keypad1, "numpad-2": kVK_ANSI_Keypad2,
        "numpad-3": kVK_ANSI_Keypad3, "numpad-4": kVK_ANSI_Keypad4, "numpad-5": kVK_ANSI_Keypad5,
        "numpad-6": kVK_ANSI_Keypad6, "numpad-7": kVK_ANSI_Keypad7, "numpad-8": kVK_ANSI_Keypad8,
        "numpad-9": kVK_ANSI_Keypad9, "numpad-add": kVK_ANSI_KeypadPlus, "numpad-subtract": kVK_ANSI_KeypadMinus,
        "numpad-multiply": kVK_ANSI_KeypadMultiply, "numpad-divide": kVK_ANSI_KeypadDivide,
        "numpad-decimal": kVK_ANSI_KeypadDecimal, "numpad-comma": kVK_JIS_KeypadComma,
        "numpad-equal": kVK_ANSI_KeypadEquals, "numpad-enter": kVK_ANSI_KeypadEnter, "numpad-clear": kVK_ANSI_KeypadClear
    ]
    
    // MARK: - Initializer
    // MARK: - Public
    func code(of press: KeyPress) throws -> UInt16 {
        let name = KeyboardLayout().name(of: press.code)
        
        guard let code = Self.codes[name] else { throw DigitError.keyMissing(name: name) }
        
        return UInt16(code)
    }
    
    // MARK: - Private
}
