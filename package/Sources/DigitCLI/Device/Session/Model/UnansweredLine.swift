//
//  UnansweredLine.swift
//  DigitCLI
//
//  Created by JSilver on 12/23/26.
//

import Foundation

/// A line whose answer could not be written, as whoever reads the answers is gone.
struct UnansweredLine: Error, CustomStringConvertible {
    // MARK: - Property
    let reason: String
    
    var description: String { "writing a reply: \(reason)" }
    
    // MARK: - Initializer
    // MARK: - Public
    // MARK: - Private
}
