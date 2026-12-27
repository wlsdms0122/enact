//
//  StatementTree.swift
//  Enact
//
//  Created by JSilver on 11/1/26.
//

import Foundation
import Warp

/// The scenario statements a run can reach, at the addresses the journal
/// records them under. It is walked the way a run nests: under a statement
/// stand the bodies its value runs, a construct's, a called scenario
/// procedure's, and a closure's where it is called and not where it is
/// written. A closure is followed through the names a `let`, an unwrap or a
/// parameter gives it, and one handed to the library is called there. Where a
/// closure is kept any other way, in a variable, inside a value or as what a
/// call returned, where it is called is not known, and its statements have no
/// address here.
///
/// Read off the scenarios' documents, whose statements and expressions the
/// document format spells.
struct StatementTree: Sendable {
    /// The closures the names in reach hold, and the scenario procedures the
    /// run came through.
    private struct Scope {
        // MARK: - Property
        var closures: [String: Closure] = [:]
        var entered: Set<String> = []
        
        // MARK: - Initializer
        // MARK: - Public
        // MARK: - Private
    }
    
    /// A procedure as the document writes it, with the closures in reach where
    /// it was written.
    private struct Closure {
        // MARK: - Property
        let procedure: Warp.Value
        let captured: [String: Closure]
        
        // MARK: - Initializer
        // MARK: - Public
        // MARK: - Private
    }
    
    /// A body a run enters. A reentry is the body of a procedure called inside
    /// itself.
    private struct Frame {
        // MARK: - Property
        let body: [Warp.Value]
        let scope: Scope
        var isReentry = false
        
        // MARK: - Initializer
        // MARK: - Public
        // MARK: - Private
    }
    
    // MARK: - Property
    // The keys a statement names what it binds under. A `set` names a path,
    // and the statement is called by its head.
    private static let namingKeys: [Warp.Name] = ["let", "var", "set"]
    private static let pathMarks: Set<Character> = [".", "[", "?"]
    
    // Every address outside a procedure called inside itself.
    var addresses: Set<StatementAddress> { Set(addresses(in: root, under: StatementAddress())) }
    
    private let procedures: [String: Warp.Value]
    private let library: [String: Signature]
    private let entry: String
    
    private var root: [Frame] {
        guard let procedure = procedures[entry] else { return [] }
        
        return [Frame(body: elements(of: field("body", of: procedure)), scope: Scope(entered: [entry]))]
    }
    
    // MARK: - Initializer
    /// The procedures are the scenarios' own, by their full names, as their
    /// documents write them, and the library every module a scenario is linked
    /// with.
    init(procedures: [String: Warp.Value], library: [Module], entry: Warp.Name) {
        self.procedures = procedures
        self.library = library.reduce(into: [:]) { declared, module in
            for (name, procedure) in module.procedures { declared[name.spelling] = procedure.signature }
        }
        self.entry = entry.spelling
    }
    
    // MARK: - Public
    /// Each segment is one statement further in, so following an address ends
    /// however the procedures call each other.
    func contains(_ address: StatementAddress) -> Bool {
        guard !address.segments.isEmpty else { return false }
        
        var frames = root
        
        for segment in address.segments {
            let named = frames.flatMap(statements).filter { statement in statement.label == segment }
            
            guard !named.isEmpty else { return false }
            
            frames = named.flatMap(\.frames)
        }
        
        return true
    }
    
    /// The addresses of the statements a name calls, outside a procedure
    /// called inside itself.
    func addresses(named label: String) -> [StatementAddress] {
        addresses
            .filter { address in address.segments.last == label }
            .sorted { one, other in one.description < other.description }
    }
    
    // MARK: - Private
    private func addresses(in frames: [Frame], under parent: StatementAddress) -> [StatementAddress] {
        frames.flatMap(statements).flatMap { statement in
            let address = parent.appending(statement.label)
            let inner = statement.frames.filter { frame in !frame.isReentry }
            
            return [address] + addresses(in: inner, under: address)
        }
    }
    
    /// A body's statements, each as a trace calls it, with the bodies that run
    /// under it.
    private func statements(of frame: Frame) -> [(label: String, frames: [Frame])] {
        var scope = frame.scope
        var found: [(label: String, frames: [Frame])] = []
        
        for (position, statement) in frame.body.enumerated() {
            let value = field("value", of: statement)
            let constant = text(field("let", of: statement))
            let introduced = constant ?? text(field("var", of: statement))
            
            found.append((
                label: name(of: statement) ?? "[\(position)]",
                frames: frames(in: value, naming: introduced, scope: scope)
            ))
            
            // Only a `let` holds one closure for good.
            if let introduced {
                scope.closures[introduced] = constant == nil ? nil : closure(value, in: scope)
            }
        }
        
        return found
    }
    
    private func name(of statement: Warp.Value) -> String? {
        for key in Self.namingKeys {
            if let name = text(field(key, of: statement)) {
                return String(name.prefix { character in !Self.pathMarks.contains(character) })
            }
        }
        
        return nil
    }
    
    /// The bodies evaluating a value enters. A form is a dictionary of one key,
    /// and the name is the statement's, which a loop, a catch and an unwrap
    /// read inside themselves.
    private func frames(in value: Warp.Value, naming name: String? = nil, scope: Scope) -> [Frame] {
        switch value {
        case let .array(items):
            return frames(in: items, scope: scope)
        
        case let .dictionary(entries):
            guard let entry = entries.entries.first, let form = text(entry.key) else { return [] }
            
            return frames(under: form, holding: entry.value, naming: name, scope: scope)
        
        default:
            return []
        }
    }
    
    private func frames(in values: [Warp.Value], scope: Scope) -> [Frame] {
        values.flatMap { value in frames(in: value, scope: scope) }
    }
    
    private func frames(under form: String, holding written: Warp.Value, naming name: String?, scope: Scope) -> [Frame] {
        var inside = scope
        
        if let name { inside.closures[name] = nil }
        
        switch form {
        case "dictionary", "return":
            return frames(in: written, scope: scope)
        
        case "struct":
            return frames(in: values(of: written), scope: scope)
        
        case "case":
            return values(of: written).flatMap { carried in frames(in: values(of: carried), scope: scope) }
        
        case "as", "as?":
            return frames(in: field("of", of: written), scope: scope)
        
        case "call":
            return frames(calling: written, from: scope)
        
        case "conditional":
            return frames(in: field("when", of: written), scope: scope)
                + frames(running: field("then", of: written), scope: scope)
                + frames(running: field("else", of: written), scope: scope)
        
        case "loop":
            return frames(in: field("while", of: written), scope: inside)
                + frames(running: field("body", of: written), scope: inside)
        
        case "try":
            return frames(running: field("body", of: written), scope: scope)
                + frames(running: field("catch", of: written), scope: inside)
        
        // The name holds what is unwrapped while `then` runs.
        case "unwrap":
            let unwrapped = field("of", of: written)
            
            if let name { inside.closures[name] = closure(unwrapped, in: scope) }
            
            return frames(in: unwrapped, scope: scope)
                + frames(running: field("then", of: written), scope: inside)
                + frames(running: field("else", of: written), scope: scope)
        
        case "switch":
            return frames(in: field("of", of: written), scope: scope)
                + values(of: field("cases", of: written)).flatMap { arm in frames(runningArm: arm, scope: scope) }
                + frames(running: field("default", of: written), scope: scope)
        
        // A reference, a leave that says nothing, and a closure, which making
        // it does not run.
        default:
            return []
        }
    }
    
    private func frames(running body: Warp.Value, scope: Scope) -> [Frame] {
        [Frame(body: elements(of: body), scope: scope)]
    }
    
    private func frames(runningArm arm: Warp.Value, scope: Scope) -> [Frame] {
        var inside = scope
        
        for name in values(of: field("binds", of: arm)).compactMap(text) { inside.closures[name] = nil }
        
        return frames(running: field("then", of: arm), scope: inside)
    }
    
    /// What a call enters beside its arguments: the closure it names, a
    /// scenario procedure's body, or the closures a library procedure is handed
    /// where it takes a procedure. A call through a contract reaches a
    /// procedure only the run knows.
    private func frames(calling call: Warp.Value, from scope: Scope) -> [Frame] {
        let callee = field("procedure", of: call)
        let arguments = elements(of: field("arguments", of: call))
        let evaluated = frames(in: [callee] + arguments, scope: scope)
        
        guard let called = text(callee) else {
            guard let closure = closure(callee, in: scope) else { return evaluated }
            
            return evaluated + [frame(calling: closure, handing: arguments, from: scope)]
        }
        
        if let procedure = procedures[called] {
            var entering = scope
            
            entering.entered.insert(called)
            
            var inner = frame(
                calling: Closure(procedure: procedure, captured: [:]),
                handing: arguments,
                from: entering
            )
            
            inner.isReentry = scope.entered.contains(called)
            
            return evaluated + [inner]
        }
        
        guard let signature = library[called] else { return evaluated }
        
        return evaluated + zip(signature.parameters, arguments).compactMap { parameter, argument in
            guard isProcedure(parameter.type), let handed = closure(argument, in: scope) else { return nil }
            
            return frame(calling: handed, handing: [], from: scope)
        }
    }
    
    /// The body of what is called, each parameter holding the closure handed
    /// at its position.
    private func frame(calling called: Closure, handing arguments: [Warp.Value], from scope: Scope) -> Frame {
        var inside = Scope(closures: called.captured, entered: scope.entered)
        
        for (position, parameter) in elements(of: field("parameters", of: called.procedure)).enumerated() {
            guard let name = text(field("name", of: parameter)) else { continue }
            
            inside.closures[name] = arguments.indices.contains(position) ? closure(arguments[position], in: scope) : nil
        }
        
        return Frame(body: elements(of: field("body", of: called.procedure)), scope: inside)
    }
    
    /// The closure a value is, written there, held by a name or unwrapped. An
    /// unwrap with a `then` is no value, as only its `then` has what it
    /// unwraps.
    private func closure(_ value: Warp.Value, in scope: Scope) -> Closure? {
        if case let .dictionary(form) = value, let procedure = form["closure"] {
            return Closure(procedure: procedure, captured: scope.closures)
        }
        
        if case let .dictionary(form) = value, case let .dictionary(unwrap)? = form["unwrap"], unwrap["then"] == nil {
            return closure(field("of", of: .dictionary(unwrap)), in: scope)
        }
        
        return text(field("ref", of: value)).flatMap { name in scope.closures[name] }
    }
    
    private func isProcedure(_ type: TypeExpression) -> Bool {
        switch type {
        case .procedure:
            return true
        
        case let .optional(wrapped):
            return isProcedure(wrapped)
        
        default:
            return false
        }
    }
    
    /// The document's parts, each nothing where it is not written.
    private func field(_ key: Warp.Name, of value: Warp.Value) -> Warp.Value {
        guard case let .dictionary(fields) = value else { return .null }
        
        return fields[key] ?? .null
    }
    
    private func values(of value: Warp.Value) -> [Warp.Value] {
        guard case let .dictionary(fields) = value else { return [] }
        
        return fields.values
    }
    
    private func elements(of value: Warp.Value) -> [Warp.Value] {
        guard case let .array(items) = value else { return [] }
        
        return items
    }
    
    private func text(_ value: Warp.Value) -> String? {
        guard case let .string(text) = value else { return nil }
        
        return text
    }
}
