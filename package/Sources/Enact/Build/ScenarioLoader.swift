//
//  ScenarioLoader.swift
//  Enact
//
//  Created by JSilver on 10/31/26.
//

import EnactWarp
import Foundation
import Warp
import WarpSyntax
import WarpYAML

/// Reads the scenario a run starts from and every scenario it reaches out of a
/// store. A scenario is found under the name its text declares, whatever its
/// file is called, and uses another as the module of that name, `uses: [Login]`,
/// to call it, `Login.main`, or to name its types. What it reaches is what it
/// uses, and what those use: no other text of the store is read against it, and
/// each of these is refused in its own text where it does not read. A name two
/// texts declare is refused where it is run or a text uses it.
struct ScenarioLoader: Sendable {
    // MARK: - Property
    let vocabulary: EnactVocabulary
    let store: ScenarioStore
    
    // MARK: - Initializer
    init(vocabulary: EnactVocabulary, store: ScenarioStore) {
        self.vocabulary = vocabulary
        self.store = store
    }
    
    // MARK: - Public
    /// The scenario a run starts from, and those it reaches.
    func load(_ root: ScenarioRoot) throws -> (root: ScenarioDocument, used: [ScenarioDocument]) {
        let sources = try sources(beside: root)
        let source = try source(of: root, among: sources)
        
        if let name = source.name, EnactVocabulary.modules.contains(name) {
            throw ScenarioRefused(
                file: source.file,
                because: "'\(name)' is a module of the vocabulary, and a scenario declares another name"
            )
        }
        
        let used = try used(by: source, among: sources)
        let frontend = try frontend(over: [source] + used, among: sources)
        
        return (
            root: try document(of: source, by: frontend, among: sources),
            used: try used.map { source in try document(of: source, by: frontend, among: sources) }
        )
    }
    
    /// The scenario of these names a call reaches: the one the called
    /// procedure's name starts with, and nil for a short name, which no
    /// scenario is called by.
    func scenario(calledAs called: String, among names: Set<String>) -> String? {
        guard let dot = called.firstIndex(of: ".") else { return nil }
        
        let module = String(called[..<dot])
        
        return names.contains(module) ? module : nil
    }
    
    // MARK: - Private
    /// Every text a name is looked for in: the store's, and one handed as the
    /// root. A file the store finds as well is the one handed.
    private func sources(beside root: ScenarioRoot) throws -> [ScenarioSource] {
        let stored = try store.sources()
        
        guard case let .source(handed) = root else { return stored }
        
        return [handed] + stored.filter { source in source.location != handed.location }
    }
    
    private func source(of root: ScenarioRoot, among sources: [ScenarioSource]) throws -> ScenarioSource {
        switch root {
        case let .named(name):
            guard let found = try source(declaring: name, among: sources) else {
                throw ScenarioLookupError.notFound(name: name, unread: try unread(among: sources))
            }
            
            return found
        
        case let .source(handed):
            guard let name = handed.name else { return handed }
            
            return try source(declaring: name, among: sources) ?? handed
        }
    }
    
    private func source(declaring name: String, among sources: [ScenarioSource]) throws -> ScenarioSource? {
        let found = sources.filter { source in source.name == name }
        
        guard found.count < 2 else { throw ScenarioLookupError.declaredTwice(name: name, files: found.map(\.file)) }
        
        return found.first
    }
    
    /// The texts the root uses and those they use. A used name no text
    /// declares is left for the front end to refuse where it is written.
    private func used(by root: ScenarioSource, among sources: [ScenarioSource]) throws -> [ScenarioSource] {
        var reached = [root]
        var position = 0
        
        while position < reached.count {
            for name in reached[position].header?.uses ?? [] where !EnactVocabulary.modules.contains(name) {
                guard !reached.contains(where: { source in source.name == name }),
                    let found = try source(declaring: name, among: sources)
                else {
                    continue
                }
                
                reached.append(found)
            }
            
            position += 1
        }
        
        return Array(reached.dropFirst())
    }
    
    /// Why each file that gives no text, and each text that is no YAML, does
    /// not read. What such a file declares is not known.
    private func unread(among sources: [ScenarioSource]) throws -> [ScenarioRefused] {
        let frontend = try vocabulary.frontend()
        
        return try sources.filter { source in source.header == nil }.compactMap { source in
            do {
                _ = try frontend.document(from: source.text.get())
                
                return nil
            } catch let refused as TextRefused {
                return ScenarioRefused(refused, in: [source])
            } catch let refused as ScenarioRefused {
                return refused
            }
        }
    }
    
    /// The front end these texts are read with, each a module the others may
    /// use under the name it declares. A text that declares no name, or one
    /// that is no identifier, is no module.
    private func frontend(over read: [ScenarioSource], among sources: [ScenarioSource]) throws -> YAMLFrontend {
        let modules = read.compactMap { source -> (module: String, source: ScenarioSource)? in
            guard let module = source.name, (try? WarpYAML.Name(module))?.isIdentifier == true else { return nil }
            
            return (module, source)
        }
        
        do {
            return try vocabulary.frontend(dependingOn: modules.map { module, source in (module, try source.text.get()) })
        } catch let refused as TextRefused {
            throw try self.refused(refused, in: modules.map(\.source), among: sources)
        }
    }
    
    /// A scenario's text spent and loaded, refused at the line and column of
    /// its file where the front end or the load refuses it, and as a file where
    /// it gives no text.
    private func document(
        of source: ScenarioSource,
        by frontend: YAMLFrontend,
        among sources: [ScenarioSource]
    ) throws -> ScenarioDocument {
        let written: (document: Data, origin: Origin)
        
        do {
            written = try frontend.document(from: source.text.get())
        } catch let refused as TextRefused {
            throw try self.refused(refused, in: [source], among: sources)
        }
        
        do {
            return try ScenarioDocument(
                try BinaryEncoding().value(from: written.document),
                origin: written.origin,
                name: source.name,
                file: source.file
            )
        } catch let refused as any WarpError {
            throw ScenarioRefused(file: source.file, refused: refused, origin: written.origin)
        }
    }
    
    /// What the front end refused of the texts read, with what the search knows
    /// of the names they write.
    private func refused(
        _ refused: TextRefused,
        in read: [ScenarioSource],
        among sources: [ScenarioSource]
    ) throws -> ScenarioRefused {
        ScenarioRefused(
            refused,
            in: read,
            finding: Set(sources.compactMap(\.name)).subtracting(EnactVocabulary.modules),
            unread: try unread(among: sources)
        )
    }
}
