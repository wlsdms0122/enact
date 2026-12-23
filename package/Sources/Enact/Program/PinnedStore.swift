//
//  PinnedStore.swift
//  Enact
//
//  Created by JSilver on 8/16/26.
//

import Foundation

// A text handed as the one to run, beside the scenarios the rest finds. It is
// found under the name it declares, or where it declares none or its file
// gives no text, its file's name: `-` for one read from stdin.
public struct PinnedStore: ScenarioStore {
    // MARK: - Property
    public let name: String
    let pinned: ScenarioSource
    let rest: ScenarioStore
    
    // MARK: - Initializer
    public init(_ source: ScenarioSource, rest: ScenarioStore) {
        self.name = source.name ?? URL(fileURLWithPath: source.file).deletingPathExtension().lastPathComponent
        self.pinned = source.named(name)
        self.rest = rest
    }
    
    public init(file: String, text: String, rest: ScenarioStore) {
        self.init(ScenarioSource(file: file, text: text), rest: rest)
    }
    
    // MARK: - Public
    // A file the rest finds as well is the pinned one.
    public func sources() throws -> [ScenarioSource] {
        try [pinned] + rest.sources().filter { source in source.location != pinned.location }
    }
    
    // MARK: - Private
}
