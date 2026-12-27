//
//  FilmReading.swift
//  Digit
//
//  Created by JSilver on 12/26/26.
//

import Foundation

/// What a film has to tell since it was read before.
struct FilmReading: Sendable {
    // MARK: - Property
    /// The last frame that came, nil where none did.
    var frame: Frame?
    /// Whether macOS gives no frames of the window for now, as of one that is minimized.
    var isSuspended = false
    /// Why macOS ended it.
    var end: DigitError?
    
    // MARK: - Initializer
    // MARK: - Public
    // MARK: - Private
}
