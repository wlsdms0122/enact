//
//  ScrollDelta.swift
//  DigitCLI
//
//  Created by JSilver on 12/25/26.
//

import ArgumentParser
import Foundation

/// How far a wheel turns, in whole points.
struct ScrollDelta: ExpressibleByArgument {
    // MARK: - Property
    let dx: Int
    let dy: Int
    
    // MARK: - Initializer
    init?(argument: String) {
        let parts = argument.split(separator: ",", omittingEmptySubsequences: false)
        
        guard parts.count == 2, let dx = Int(parts[0]), let dy = Int(parts[1]) else { return nil }
        
        self.dx = dx
        self.dy = dy
    }
    
    // MARK: - Public
    // MARK: - Private
}
