//
//  Value+Text.swift
//  EnactWarp
//
//  Created by JSilver on 12/25/26.
//

import Foundation
import Warp

extension Warp.Value {
    /// A `String?`, null for none.
    static func text(_ text: String?) -> Warp.Value {
        text.map(Warp.Value.string) ?? .null
    }
    
    func optionalText() throws -> String? {
        switch self {
        case let .string(text):
            text
        
        case .null:
            nil
        
        default:
            throw RunRefused("\(self) stands where text is declared")
        }
    }
}
