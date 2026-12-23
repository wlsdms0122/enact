//
//  ScenarioSource.swift
//  Enact
//
//  Created by JSilver on 11/12/26.
//

import Foundation

// A scenario's text or why its file gives none, the file it was read from,
// and the name it is found under, none for a text that declares none and for
// a file that gives no text.
public struct ScenarioSource: Sendable, Equatable {
    // MARK: - Property
    public let name: String?
    public let file: String
    public let text: Result<String, ScenarioRefused>
    
    // The file wherever it is reached from, so one file reached twice is one.
    var location: String {
        URL(fileURLWithPath: file).standardizedFileURL.resolvingSymlinksInPath().path
    }
    
    // MARK: - Initializer
    // A text, found under the name it declares.
    public init(file: String, text: String) {
        self.init(name: (try? ScenarioHeader(text))?.module, file: file, text: .success(text))
    }
    
    // A file that gives no text, and why.
    public init(file: String, unread reason: String) {
        self.init(name: nil, file: file, text: .failure(ScenarioRefused(file: file, unread: reason)))
    }
    
    // The text a file holds.
    public init(reading file: String) {
        do {
            self.init(file: file, text: try String(contentsOf: URL(fileURLWithPath: file), encoding: .utf8))
        } catch {
            self.init(file: file, unread: error.localizedDescription)
        }
    }
    
    private init(name: String?, file: String, text: Result<String, ScenarioRefused>) {
        self.name = name
        self.file = file
        self.text = text
    }
    
    // MARK: - Public
    // The same source, found under this name.
    func named(_ name: String) -> ScenarioSource {
        ScenarioSource(name: name, file: file, text: text)
    }
    
    // MARK: - Private
}
