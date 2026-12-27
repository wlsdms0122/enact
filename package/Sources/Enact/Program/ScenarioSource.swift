//
//  ScenarioSource.swift
//  Enact
//
//  Created by JSilver on 11/12/26.
//

import Foundation

/// A scenario's text or why its file gives none, the file it was read from,
/// and what the text says of itself, nothing where it is no YAML or is not
/// there.
public struct ScenarioSource: Sendable, Equatable {
    // MARK: - Property
    public let file: String
    public let text: Result<String, ScenarioRefused>
    
    let header: ScenarioHeader?
    
    /// The name the text declares, which it is found and used under.
    public var name: String? { header?.module }
    
    /// The file wherever it is reached from, so one file reached twice is one.
    var location: String {
        URL(fileURLWithPath: file).standardizedFileURL.resolvingSymlinksInPath().path
    }
    
    // MARK: - Initializer
    public init(file: String, text: String) {
        self.file = file
        self.text = .success(text)
        self.header = try? ScenarioHeader(text)
    }
    
    /// A file that gives no text, and why.
    public init(file: String, unread reason: String) {
        self.file = file
        self.text = .failure(ScenarioRefused(file: file, because: reason))
        self.header = nil
    }
    
    /// The text a file holds.
    public init(reading file: String) {
        do {
            self.init(file: file, text: try String(contentsOf: URL(fileURLWithPath: file), encoding: .utf8))
        } catch {
            self.init(file: file, unread: error.localizedDescription)
        }
    }
    
    // MARK: - Public
    // MARK: - Private
}
