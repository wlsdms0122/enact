//
//  AccessibilityElementQuery+Screen.swift
//  Digit
//
//  Created by JSilver on 12/24/26.
//

import CoreGraphics
import FBSimulatorAX

extension AccessibilityElementQuery {
    /// The element that answers at a point of the screen, refused off it.
    static func element(at point: Point, on screen: Screen) throws -> AccessibilityElementQuery {
        try screen.refuseOutside(point)
        
        return .point(CGPoint(x: point.x, y: point.y))
    }
}
