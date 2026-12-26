//
//  Value+Frame.swift
//  EnactWarp
//
//  Created by JSilver on 12/25/26.
//

import Digit
import Foundation
import Warp

extension Warp.Value {
    init(_ frame: Element.Frame) throws {
        self = try .holding(
            [
                (name: "x", value: .double(frame.x)),
                (name: "y", value: .double(frame.y)),
                (name: "width", value: .double(frame.width)),
                (name: "height", value: .double(frame.height))
            ],
            named: EnactVocabulary.frameType
        )
    }
}
