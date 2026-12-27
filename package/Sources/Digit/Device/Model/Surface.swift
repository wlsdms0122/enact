//
//  Surface.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

/// What an operation is done to, where a simulator does it to its screen and a Mac to a window.
public enum Surface: Sendable {
    case screen
    case window
}
