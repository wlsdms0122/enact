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

// Reads a scenario and every scenario it reaches out of a store. A scenario
// is found under the name its text declares, whatever its file is called, and
// uses another as the module of that name, `uses: [Login]`, to call it,
// `Login.main`, or to name its types. What it reaches is what it uses, and
// what those use: no other text of the store is read against it, and each of
// these is refused in its own text where it does not read. A text declaring
// one of the vocabulary's modules is found under no name, and a name two
// texts declare is refused where it is run or a text uses it.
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
    // The scenario under the name and the scenarios it reaches, by name.
    func load(_ name: String) throws -> [String: ScenarioDocument] {
        let sources = try store.sources()
        let names = Set(sources.compactMap(\.name)).subtracting(EnactVocabulary.modules)
        let reached = try reached(from: name, among: sources)
        let frontend = try frontend(over: reached.values.sorted { one, other in one.file < other.file }, finding: names)

        return try reached.mapValues { source in try document(of: source, by: frontend, finding: names) }
    }

    // The scenario among the documents a call reaches: the one under the name
    // the called procedure's name starts with, and nil for a short name, which
    // no scenario is called by.
    func scenario(calledAs called: String, among documents: [String: ScenarioDocument]) -> String? {
        guard let dot = called.firstIndex(of: ".") else { return nil }

        let module = String(called[..<dot])

        return documents[module] == nil ? nil : module
    }

    // MARK: - Private
    // The text under the name, those it uses and those they use. A used name
    // no text declares is left for the front end to refuse where it is
    // written, unless a text that does not read may be the one declaring it.
    private func reached(from name: String, among sources: [ScenarioSource]) throws -> [String: ScenarioSource] {
        let named = sources.reduce(into: [String: [ScenarioSource]]()) { named, source in
            guard let module = source.name, !EnactVocabulary.modules.contains(module) else { return }

            named[module, default: []].append(source)
        }
        var reached: [String: ScenarioSource] = [:]
        var pending = [name]

        while let next = pending.popLast() {
            guard reached[next] == nil else { continue }

            let found = named[next] ?? []

            guard found.count < 2 else { throw ScenarioLookupError.declaredTwice(name: next, files: found.map(\.file)) }

            guard let source = found.first else {
                let unread = try unread(among: sources)

                guard next != name, unread.isEmpty else { throw ScenarioLookupError.notFound(name: next, unread: unread) }

                continue
            }

            reached[next] = source
            pending += (header(of: source)?.uses ?? []).filter { module in
                !EnactVocabulary.modules.contains(module)
            }
        }

        return reached
    }

    // What the source's text says of itself, nil where there is no text or it
    // is no YAML.
    private func header(of source: ScenarioSource) -> ScenarioHeader? {
        try? ScenarioHeader(source.text.get())
    }

    // Why each file that gives no text, and each text that is no YAML, does
    // not read. What such a file declares is not known.
    private func unread(among sources: [ScenarioSource]) throws -> [ScenarioRefused] {
        let frontend = try vocabulary.frontend()

        return try sources.filter { source in header(of: source) == nil }.compactMap { source in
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

    // The front end these texts are read with, each a module the others may
    // use under the name it declares. A text that declares no name, or one
    // that is no identifier, is no module.
    private func frontend(over sources: [ScenarioSource], finding names: Set<String>) throws -> YAMLFrontend {
        let modules = sources.compactMap { source -> (module: String, source: ScenarioSource)? in
            guard let module = header(of: source)?.module,
                (try? WarpYAML.Name(module))?.isIdentifier == true
            else {
                return nil
            }

            return (module, source)
        }

        do {
            return try vocabulary.frontend(dependingOn: modules.map { module, source in (module, try source.text.get()) })
        } catch let refused as TextRefused {
            throw ScenarioRefused(refused, in: modules.map(\.source), finding: names)
        }
    }

    // A scenario's text spent and loaded, refused at the line and column of
    // its file where the front end or the load refuses it, and as a file where
    // it gives no text.
    private func document(
        of source: ScenarioSource,
        by frontend: YAMLFrontend,
        finding names: Set<String>
    ) throws -> ScenarioDocument {
        let written: (document: Data, origin: Origin)

        do {
            written = try frontend.document(from: source.text.get())
        } catch let refused as TextRefused {
            throw ScenarioRefused(refused, in: [source], finding: names)
        }

        do {
            return try ScenarioDocument(
                try BinaryEncoding().value(from: written.document),
                origin: written.origin,
                file: source.file
            )
        } catch let refused as any WarpError {
            throw ScenarioRefused(file: source.file, refused: refused, origin: written.origin)
        }
    }
}
