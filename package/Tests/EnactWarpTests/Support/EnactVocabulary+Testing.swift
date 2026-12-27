//
//  EnactVocabulary+Testing.swift
//  EnactWarpTests
//
//  Created by JSilver on 10/31/26.
//

@testable import EnactWarp
import Foundation

extension EnactVocabulary {
    static let shipped = Result { try EnactVocabulary() }
}
