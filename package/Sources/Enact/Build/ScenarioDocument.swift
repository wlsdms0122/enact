//
//  ScenarioDocument.swift
//  Enact
//
//  Created by JSilver on 10/31/26.
//

import Foundation
import Warp
import WarpSyntax
import WarpYAML

/// A scenario as the front end wrote it: its document and where in the text
/// each of its places stands, the module the build takes, the name its text
/// declares, the file it was read from, and every procedure it calls by name.
struct ScenarioDocument: Sendable {
    // MARK: - Property
    let document: Warp.Value
    let origin: Origin
    let module: Module
    let name: String?
    let file: String
    let called: Set<String>
    
    /// The procedures the document declares, by the names a call writes, as it
    /// writes them: its own, and those it gives a type, where it declares the
    /// type or extends it.
    var procedures: [String: Warp.Value] {
        guard case let .dictionary(fields) = document else { return [:] }
        
        var procedures = Self.procedures(in: document)
        
        for case let .dictionary(given)? in [fields["types"], fields["extensions"]] {
            for case let (.string(head), giving) in given.entries {
                for (member, procedure) in Self.procedures(in: giving) {
                    procedures["\(Self.type(of: head)).\(member)"] = procedure
                }
            }
        }
        
        return procedures
    }
    
    /// The procedure a run of this scenario starts from: its public one
    /// called main, the shortest spelling where a text declares more than one.
    var entry: Warp.Name? {
        module.procedures.keys
            .filter { name in name.spelling.split(separator: ".").last == "main" && module.procedures[name]?.access == .public }
            .min { one, other in (one.spelling.count, one.spelling) < (other.spelling.count, other.spelling) }
    }
    
    // MARK: - Initializer
    init(_ document: Warp.Value, origin: Origin, name: String?, file: String) throws {
        self.document = document
        self.origin = origin
        self.module = try Loader().load(document)
        self.name = name
        self.file = file
        self.called = Self.strings(under: ["procedure"], in: document)
    }
    
    // MARK: - Public
    // MARK: - Private
    private static func procedures(in declaration: Warp.Value) -> [String: Warp.Value] {
        guard case let .dictionary(fields) = declaration, case let .dictionary(declared)? = fields["procedures"] else {
            return [:]
        }
        
        return declared.entries.reduce(into: [:]) { procedures, entry in
            guard case let .string(name) = entry.key else { return }
            
            procedures[name] = entry.value
        }
    }
    
    /// The type a head is about, `Array` of `Array<some T>`. An Optional's is
    /// written by its `?` alone.
    private static func type(of head: String) -> String {
        head.hasSuffix("?") ? "Optional" : String(head.prefix { character in character != "<" })
    }
    
    /// A call names its procedure under `procedure`, wherever in the document
    /// it stands.
    private static func strings(under keys: Set<String>, in value: Warp.Value) -> Set<String> {
        switch value {
        case let .dictionary(entries):
            entries.entries.reduce(into: []) { names, entry in
                if case let .string(key) = entry.key, keys.contains(key), case let .string(name) = entry.value {
                    names.insert(name)
                }
                
                names.formUnion(Self.strings(under: keys, in: entry.value))
            }
        
        case let .array(items):
            items.reduce(into: []) { names, item in names.formUnion(Self.strings(under: keys, in: item)) }
        
        case let .struct(held):
            held.values.reduce(into: []) { names, field in names.formUnion(Self.strings(under: keys, in: field)) }
        
        default:
            []
        }
    }
}
