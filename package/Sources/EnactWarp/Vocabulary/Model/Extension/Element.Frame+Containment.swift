//
//  Element.Frame+Containment.swift
//  EnactWarp
//
//  Created by JSilver on 11/13/26.
//

import Digit
import Foundation

extension Element.Frame {
    // A frame with no area is no place on the screen: it lies within none, and meets none.
    
    /// Whether another frame lies wholly within this one.
    func contains(_ inner: Element.Frame) -> Bool {
        !inner.isEmpty
            && inner.x >= x
            && inner.y >= y
            && inner.x + inner.width <= x + width
            && inner.y + inner.height <= y + height
    }
    
    /// Whether another frame and this one share a part of the screen.
    func intersects(_ other: Element.Frame) -> Bool {
        !isEmpty
            && !other.isEmpty
            && other.x < x + width
            && x < other.x + other.width
            && other.y < y + height
            && y < other.y + other.height
    }
}
