//
//  Frame.swift
//  Digit
//
//  Created by JSilver on 12/26/26.
//

import Foundation

/// A picture of a window and the moment it is of, in seconds of the clock of the host.
struct Frame: Sendable {
    // MARK: - Property
    let picture: Picture
    /// A picture asked for by itself is of some moment between the asking and the answer.
    let moment: ClosedRange<Double>
    
    // MARK: - Initializer
    // MARK: - Public
    // MARK: - Private
}
