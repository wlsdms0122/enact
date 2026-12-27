//
//  ScenarioHeader.swift
//  Enact
//
//  Created by JSilver on 11/4/26.
//

import Foundation
import Yams

/// What a scenario's text says of itself as a module: the name it declares,
/// which is the module a caller uses, and the modules it writes under `uses:`.
struct ScenarioHeader: Sendable, Equatable {
    // MARK: - Property
    let module: String?
    let uses: [String]
    
    // MARK: - Initializer
    /// A text that is no YAML is refused. A scalar is text unless the front
    /// end reads it as null, so a module may be called `On`.
    init(_ text: String) throws {
        let written = try Yams.load(yaml: text, try Resolver.basic.appending(.null, "^(~|null|)$")) as? [String: Any]
        
        self.module = written?["name"] as? String
        self.uses = written?["uses"] as? [String] ?? []
    }
    
    // MARK: - Public
    // MARK: - Private
}
