//
//  LibraryText.swift
//  EnactCLI
//
//  Created by JSilver on 12/28/26.
//

import Enact
import Foundation

/// The declarations of the library as a person reads them.
struct LibraryText {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Public
    /// A line for each.
    func lines(of library: LibraryListing) -> String {
        (library.procedures.map(line) + library.types.map(line)).joined(separator: "\n")
    }
    
    /// Each with all that is declared of it.
    func whole(_ library: LibraryListing) -> String {
        (library.procedures.map(whole) + library.types.map(line)).joined(separator: "\n")
    }
    
    // MARK: - Private
    private func whole(_ procedure: LibraryProcedure) -> String {
        let hints = procedure.parameters.compactMap { parameter in
            parameter.hint.map { hint in "  \(parameter.name): \(hint)" }
        }
        let failing: [String] = switch procedure.failing {
        case .anything:
            ["  fails with anything"]
        
        case let .kinds(kinds):
            kinds.isEmpty ? [] : ["  fails with \(kinds.joined(separator: ", "))"]
        }
        
        return ([line(procedure), "  \(procedure.description)"] + hints + failing).joined(separator: "\n")
    }
    
    private func line(_ procedure: LibraryProcedure) -> String {
        let parameters = procedure.parameters.map { parameter in
            "\(parameter.name): \(parameter.type)" + (parameter.default.map { value in " = \(value)" } ?? "")
        }
        
        return (procedure.isConst ? "const " : "")
            + (procedure.isIsolated ? "isolated " : "")
            + "\(procedure.name)(\(parameters.joined(separator: ", ")))"
            + (procedure.returns.map { type in " -> \(type)" } ?? "")
    }
    
    private func line(_ type: LibraryType) -> String {
        switch type.shape {
        case let .fields(fields):
            "\(type.name) { \(text(fields)) }"
        
        case let .cases(cases):
            "\(type.name): " + cases
                .map { one in one.fields.isEmpty ? one.name : "\(one.name) { \(text(one.fields)) }" }
                .joined(separator: ", ")
        }
    }
    
    private func text(_ fields: [LibraryField]) -> String {
        fields.map { field in "\(field.name): \(field.type)" }.joined(separator: ", ")
    }
}
