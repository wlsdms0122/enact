//
//  ModuleMention.swift
//  Enact
//
//  Created by JSilver on 12/24/26.
//

import Foundation
import WarpYAML
import Yams

/// What a text writes where a refusal of it stands, and the modules named
/// there: `Login` of `Login.main` in a call, or of `Login.Account` in a type. A
/// refusal stands at a key, for what the key writes and what is written under
/// it, or at an element of a list.
struct ModuleMention {
    // MARK: - Property
    let written: [String]
    
    var modules: [String] { written.flatMap(Self.modules) }
    
    // MARK: - Initializer
    /// Nothing for a text that is no YAML, or that writes no name there.
    init(in text: String, at position: Origin.Position) {
        let root = (try? Yams.compose(yaml: text)) ?? nil
        
        self.written = root.map { root in Self.written(at: position, in: root) } ?? []
    }
    
    // MARK: - Public
    // MARK: - Private
    private static func written(at position: Origin.Position, in node: Yams.Node) -> [String] {
        switch node {
        case let .scalar(scalar):
            stands(node, at: position) ? [scalar.string] : []
        
        case let .sequence(sequence):
            sequence.flatMap { element in written(at: position, in: element) }
        
        case let .mapping(mapping):
            mapping.flatMap { key, value in
                stands(key, at: position)
                    ? [key.scalar?.string, value.scalar?.string].compactMap { text in text }
                    : written(at: position, in: value)
            }
        
        case .alias:
            []
        }
    }
    
    private static func stands(_ node: Yams.Node, at position: Origin.Position) -> Bool {
        node.mark.map { mark in mark.line == position.line && mark.column == position.column } ?? false
    }
    
    /// The first part of each full name in a spelling, `Login` twice of
    /// `Dictionary<Login.Key, Login.Account>`.
    private static func modules(in spelling: String) -> [String] {
        spelling.split { character in !(character.isLetter || character.isNumber || character == "_" || character == ".") }
            .compactMap { name in
                name.firstIndex(of: ".").map { dot in String(name[..<dot]) }
            }
    }
}
