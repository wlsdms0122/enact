//
//  DraftText.swift
//  EnactCLI
//
//  Created by JSilver on 12/24/26.
//

import Foundation

/// Text a draft is given, by a person, a device or a file, as a line of YAML
/// holds it: what would end the line, or is no character of a YAML text, is
/// escaped as a double-quoted scalar escapes it.
struct DraftText {
    // MARK: - Property
    let text: String
    
    /// As a double-quoted scalar.
    var quoted: String {
        let escaped = text.unicodeScalars.map { scalar in
            switch scalar {
            case "\\":
                "\\\\"
            
            case "\"":
                "\\\""
            
            default:
                Self.onALine(scalar)
            }
        }
        
        return "\"\(escaped.joined())\""
    }
    
    /// As a comment, to the end of its line.
    var comment: String {
        "# \(text.unicodeScalars.map(Self.onALine).joined())"
    }
    
    // MARK: - Initializer
    init(_ text: String) {
        self.text = text
    }
    
    // MARK: - Public
    // MARK: - Private
    /// Beside the control characters, a next line, a line separator and a
    /// paragraph separator end a line of YAML.
    private static func onALine(_ scalar: Unicode.Scalar) -> String {
        switch scalar.value {
        case 0x0A:
            "\\n"
        
        case 0x09:
            "\\t"
        
        case 0..<0x20, 0x7F..<0xA0, 0x2028, 0x2029, 0xFEFF, 0xFFFE, 0xFFFF:
            String(format: "\\u%04X", scalar.value)
        
        default:
            String(scalar)
        }
    }
}
