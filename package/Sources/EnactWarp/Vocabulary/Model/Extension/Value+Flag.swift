//
//  Value+Flag.swift
//  EnactWarp
//
//  Created by JSilver on 12/25/26.
//

import Foundation
import Warp

extension Warp.Value {
    /// A `Bool?`, null for none.
    static func flag(_ flag: Bool?) -> Warp.Value {
        flag.map(Warp.Value.bool) ?? .null
    }
    
    func optionalFlag() throws -> Bool? {
        switch self {
        case let .bool(flag):
            flag
        
        case .null:
            nil
        
        default:
            throw RunRefused("\(self) stands where a flag is declared")
        }
    }
}
