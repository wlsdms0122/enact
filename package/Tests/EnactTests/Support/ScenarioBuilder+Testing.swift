//
//  ScenarioBuilder+Testing.swift
//  EnactTests
//
//  Created by JSilver on 10/31/26.
//

@testable import Enact
@testable import EnactWarp
import Foundation

extension ScenarioBuilder {
    static let shipped = EnactVocabulary.shipped.map { vocabulary in ScenarioBuilder(vocabulary: vocabulary) }
}
