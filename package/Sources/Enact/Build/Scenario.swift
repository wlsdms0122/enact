//
//  Scenario.swift
//  Enact
//
//  Created by JSilver on 10/31/26.
//

import EnactWarp
import Foundation
import Warp

/// A scenario built: the image of it and the scenarios it reaches, the
/// procedure a run starts from, and what each scenario calls and can ask a
/// device to do.
public struct Scenario: Sendable {
    public struct Calls: Sendable, Equatable, Encodable {
        // MARK: - Property
        public let scenario: String
        public let calls: [String]
        public let verbs: [String]
        
        // MARK: - Initializer
        // MARK: - Public
        // MARK: - Private
    }
    
    // MARK: - Property
    public let name: String
    public let scenarios: [String]
    public let graph: [Calls]
    
    /// None for a scenario with no public `main`, which builds for the
    /// scenarios that call it and is not run.
    public let entry: ScenarioEntry?
    
    let image: Image
    
    /// Every procedure the scenarios declare, by its qualified name.
    let procedures: [Warp.Name: Procedure]
    
    // MARK: - Initializer
    init(root: ScenarioRoot, loader: ScenarioLoader, builder: ScenarioBuilder) async throws {
        let (entry, used) = try loader.load(root)
        
        // By the name each is called, the root by the run's. A root that
        // declares none may reach the scenario that declares that name.
        let documents = ([entry] + used).sorted { one, other in
            (one.name ?? root.name, one.name == nil ? 0 : 1) < (other.name ?? root.name, other.name == nil ? 0 : 1)
        }
        let modules = Set(documents.compactMap(\.name))
        
        let image: Image
        
        do {
            image = try await builder.image(of: documents.map(\.module))
        } catch let refused as any WarpError {
            throw ScenarioRefused(refused, among: documents)
        }
        
        self.name = root.name
        self.scenarios = documents.map { document in document.name ?? root.name }
        self.graph = try documents.map { document in
            let calls = Set(document.called.compactMap { called in loader.scenario(calledAs: called, among: modules) })
                .filter { called in called != document.name }
            let verbs = try document.entry.map { entry in
                Set(try NativeTable().requests(reachedFrom: entry, in: image).values.joined())
            } ?? []
            
            return Calls(scenario: document.name ?? root.name, calls: calls.sorted(), verbs: verbs.sorted())
        }
        self.image = image
        self.procedures = documents.reduce(into: [:]) { procedures, document in
            procedures.merge(document.module.procedures) { declared, _ in declared }
        }
        self.entry = ScenarioEntry(of: entry, named: root.name, among: documents, vocabulary: loader.vocabulary)
    }
    
    // MARK: - Public
    // MARK: - Private
}
