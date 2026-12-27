//
//  Element.Frame+Value.swift
//  EnactWarp
//
//  Created by JSilver on 12/25/26.
//

import Digit
import Foundation
import Warp

extension Element.Frame {
    /// The area an `Enact.Frame` is.
    init(_ value: Warp.Value) throws {
        guard case let .struct(held) = value,
            case let .double(x) = held["x"],
            case let .double(y) = held["y"],
            case let .double(width) = held["width"],
            case let .double(height) = held["height"]
        else {
            throw RunRefused("\(value) is not an \(EnactVocabulary.frameType)")
        }
        
        self.init(x: x, y: y, width: width, height: height)
    }
}
