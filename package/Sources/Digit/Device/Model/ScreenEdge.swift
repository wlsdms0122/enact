//
//  ScreenEdge.swift
//  Digit
//
//  Created by JSilver on 12/23/26.
//

import Foundation

/// An edge of the screen as it is turned now.
enum ScreenEdge: Sendable, CaseIterable {
    case top
    case bottom
    case left
    case right
}
