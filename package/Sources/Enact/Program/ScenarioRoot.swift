//
//  ScenarioRoot.swift
//  Enact
//
//  Created by JSilver on 12/24/26.
//

import Foundation

/// The scenario a run starts from: the one a store finds under the name, or a
/// text handed as it is, which nothing looks for and which may declare none.
public enum ScenarioRoot: Sendable, Equatable {
    case named(String)
    case source(ScenarioSource)
    
    // MARK: - Property
    /// What a run of it is called: the name its text declares, or where it
    /// declares none or its file gives no text, its file's name: `-` for one
    /// read from stdin.
    public var name: String {
        switch self {
        case let .named(name):
            name
        
        case let .source(source):
            source.name ?? URL(fileURLWithPath: source.file).deletingPathExtension().lastPathComponent
        }
    }
    
    // MARK: - Initializer
    // MARK: - Public
    // MARK: - Private
}
