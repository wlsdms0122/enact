//
//  AccessibilityProvider.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

/// What accessibility gives of an application of the Mac. Every frame is from the top left
/// of the main display.
protocol AccessibilityProvider: Sendable {
    func application(_ process: Int32) throws -> AccessibilityApplication
    
    /// Nil for an application with no menu bar.
    func menuBar(of process: Int32) throws -> AccessibilityNode?
}
