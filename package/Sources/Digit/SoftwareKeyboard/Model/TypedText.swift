//
//  TypedText.swift
//  Digit
//
//  Created by JSilver on 12/23/26.
//

import Foundation

/// The text the software keyboard's keys tapped in a row come to, with the jamo of
/// the Korean two-set keyboard composed as the keyboard composes them: the ones typed
/// with no other key between are one run, composed anew as it grows and shrinks.
public struct TypedText: Sendable, Equatable {
    // MARK: - Property
    public var text: String { committed + Self.composed(run) }
    public var isEmpty: Bool { committed.isEmpty && run.isEmpty }
    /// Whether typing the text gives it again. A jamo that stands after a syllable it
    /// would join does not.
    public var isRetypable: Bool {
        zip(text, text.dropFirst()).allSatisfy { previous, character in !Dubeolsik().joins(character, after: previous) }
    }
    
    private var committed = ""
    private var run: [Character] = []
    
    // MARK: - Initializer
    public init() {}
    
    // MARK: - Public
    public mutating func append(_ key: Character) {
        guard !Dubeolsik().isJamo(key) else {
            run.append(key)
            
            return
        }
        
        commit()
        committed.append(key)
    }
    
    /// A delete takes back a jamo of the run, and a whole character before it.
    public mutating func delete() {
        if run.isEmpty {
            _ = committed.popLast()
        } else {
            run.removeLast()
        }
    }
    
    /// Ends the run, as switching the keyboard does.
    public mutating func commit() {
        committed += Self.composed(run)
        run = []
    }
    
    // MARK: - Private
    /// Each character takes the jamo that compose with it, but for a last consonant the
    /// vowel after it takes as its own.
    private static func composed(_ run: [Character]) -> String {
        let inputMethod = Dubeolsik()
        var text = ""
        var composing: [Character] = []
        
        for jamo in run {
            if inputMethod.composed(composing + [jamo]) != nil {
                composing.append(jamo)
            } else if let last = composing.last, composing.count > 1, inputMethod.composed([last, jamo]) != nil {
                text += inputMethod.composed(Array(composing.dropLast())).map(String.init) ?? ""
                composing = [last, jamo]
            } else {
                text += inputMethod.composed(composing).map(String.init) ?? ""
                composing = [jamo]
            }
        }
        
        return text + (inputMethod.composed(composing).map(String.init) ?? "")
    }
}
