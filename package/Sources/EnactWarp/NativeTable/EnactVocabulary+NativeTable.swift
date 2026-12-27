//
//  EnactVocabulary+NativeTable.swift
//  EnactWarp
//
//  Created by JSilver on 12/27/26.
//

import Foundation

extension EnactVocabulary {
    /// The vocabulary over the natives of the table.
    package init() throws {
        try self.init(natives: NativeTable().module())
    }
}
