//
//  ScenarioOption.swift
//  EnactCLI
//
//  Created by JSilver on 8/16/26.
//

import ArgumentParser
import Digit
import DigitCLI
import Enact
import Foundation

struct ScenarioOption: ParsableArguments {
    // MARK: - Property
    @Argument(help: "Scenario: the name one declares (found in --path), a file path, or '-' for stdin.")
    var scenario: String
    
    @Option(name: .customLong("path"), help: "A directory scenarios are found in, at any depth. Repeatable.")
    var paths: [String] = []
    
    // MARK: - Initializer
    // MARK: - Public
    /// The scenario a run starts from, and the store every scenario it uses is
    /// found in. The scenarios a run may use are those under --path alone,
    /// wherever the file run is. A file that is not there is a mistake of the
    /// command line, and one that is there and gives no text is a scenario that
    /// does not read.
    func entry() throws -> (root: ScenarioRoot, store: ScenarioStore) {
        let store = SearchPathStore(roots: paths.map { URL(fileURLWithPath: $0, isDirectory: true) })
        
        switch ScenarioReference(scenario) {
        case .stdin:
            return (.source(Self.standardInput()), store)
        
        case let .path(path):
            guard FileManager.default.fileExists(atPath: path) else { throw ValidationError("there is no file at \(path)") }
            
            return (.source(ScenarioSource(reading: path)), store)
        
        case let .name(name):
            guard !paths.isEmpty else {
                throw ValidationError(
                    "'\(name)' holds no / and no ending .yaml, so it is a name, "
                        + "and there is no --path to find a name in"
                )
            }
            
            return (.named(name), store)
        }
    }
    
    // MARK: - Private
    private static func standardInput() -> ScenarioSource {
        do {
            return ScenarioSource(file: "-", text: try StandardInput().text(as: "a scenario"))
        } catch {
            return ScenarioSource(file: "-", unread: "\(error)")
        }
    }
}
