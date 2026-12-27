//
//  Permission.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

/// What a device allows whoever works it, or does not.
public enum Permission: String, Encodable, Sendable, CaseIterable {
    /// To read the screen and give it input.
    case control
    /// To take pictures and videos of the screen.
    case capture
}
