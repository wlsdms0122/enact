//
//  WindowTarget.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

struct WindowTarget: Sendable, Equatable {
    // MARK: - Property
    let process: Int32
    let window: Int
    /// The top left of the window, from the top left of the main display.
    let origin: Point
    
    // MARK: - Initializer
    // MARK: - Public
    // MARK: - Private
}
