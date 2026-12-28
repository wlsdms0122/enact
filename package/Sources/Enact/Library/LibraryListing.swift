//
//  LibraryListing.swift
//  Enact
//
//  Created by JSilver on 12/28/26.
//

import EnactWarp
import Foundation
import Warp
import Yams

/// What a scenario can be written with: the public procedures of the module `Enact`, in the
/// order its text has them, and its types by their names.
public struct LibraryListing: Sendable, Equatable, Encodable {
    // MARK: - Property
    public let procedures: [LibraryProcedure]
    public let types: [LibraryType]
    
    // MARK: - Initializer
    init(procedures: [LibraryProcedure], types: [LibraryType]) {
        self.procedures = procedures
        self.types = types
    }
    
    public init() throws {
        let declarations = try Yams.compose(yaml: EnactVocabulary.libraryText)?.mapping?["procedures"]?.mapping ?? [:]
        
        self.init(
            procedures: declarations.compactMap { name, declared in Self.procedure(name, declared) },
            types: try EnactVocabulary.declaredTypes()
                .sorted { one, other in one.key.spelling < other.key.spelling }
                .compactMap { name, declared in Self.type(name.spelling, declared) }
        )
    }
    
    // MARK: - Public
    /// The one of this name alone, a procedure's with the module's name before it or without.
    /// Nil where the library declares none.
    public func only(_ name: String) -> LibraryListing? {
        let procedures = procedures.filter { procedure in [procedure.name, "Enact.\(procedure.name)"].contains(name) }
        let types = types.filter { type in type.name == name }
        
        guard !procedures.isEmpty || !types.isEmpty else { return nil }
        
        return LibraryListing(procedures: procedures, types: types)
    }
    
    // MARK: - Private
    private static func procedure(_ name: Node, _ declared: Node) -> LibraryProcedure? {
        guard let name = name.scalar?.string,
            let declared = declared.mapping,
            declared["access"]?.scalar?.string == "public"
        else {
            return nil
        }
        
        return LibraryProcedure(
            name: name,
            description: declared["description"]?.scalar?.string ?? "",
            isConst: declared["const"]?.bool == true,
            isIsolated: declared["isolated"]?.bool == true,
            parameters: (declared["parameters"]?.sequence ?? []).flatMap { written in parameters(written) },
            returns: declared["returns"].map(spelling),
            failing: failing(declared["failing"])
        )
    }
    
    /// A parameter is its name beside its type, or beside a mapping that says more than it.
    private static func parameters(_ written: Node) -> [LibraryParameter] {
        (written.mapping ?? [:]).compactMap { name, declared in
            guard let name = name.scalar?.string else { return nil }
            guard let mapping = declared.mapping else {
                return LibraryParameter(name: name, type: spelling(declared), default: nil, hint: nil)
            }
            
            return LibraryParameter(
                name: name,
                type: mapping["type"].map(spelling) ?? "Any",
                default: mapping["default"].map(spelling),
                hint: mapping["hint"]?.scalar?.string
            )
        }
    }
    
    private static func failing(_ declared: Node?) -> LibraryFailing {
        if declared?.scalar?.string == "anything" { return .anything }
        
        return .kinds((declared?.sequence ?? []).compactMap { kind in kind.scalar?.string })
    }
    
    /// A value on one line, in the notation a scenario is written in.
    private static func spelling(_ node: Node) -> String {
        if let mapping = node.mapping {
            let pairs = mapping.map { key, value in "\(spelling(key)): \(spelling(value))" }
            
            return "{ \(pairs.joined(separator: ", ")) }"
        }
        
        if let sequence = node.sequence { return "[\(sequence.map(spelling).joined(separator: ", "))]" }
        
        return node.scalar?.string ?? ""
    }
    
    /// Nil for a second spelling of another type.
    private static func type(_ name: String, _ declared: TypeDeclaration) -> LibraryType? {
        switch declared {
        case let .struct(declared, _, _):
            LibraryType(name: name, shape: .fields(fields(declared)))
        
        case let .enum(cases, _, _):
            LibraryType(
                name: name,
                shape: .cases(
                    cases
                        .sorted { one, other in one.key.spelling < other.key.spelling }
                        .map { name, declared in LibraryType.Case(name: name.spelling, fields: fields(declared)) }
                )
            )
        
        case .alias:
            nil
        }
    }
    
    private static func fields(_ declared: [Warp.Name: TypeExpression]) -> [LibraryField] {
        declared
            .sorted { one, other in one.key.spelling < other.key.spelling }
            .map { name, type in LibraryField(name: name.spelling, type: type.rendered) }
    }
}
