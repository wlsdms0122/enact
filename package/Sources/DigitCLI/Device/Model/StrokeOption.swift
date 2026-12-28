//
//  StrokeOption.swift
//  DigitCLI
//
//  Created by JSilver on 8/16/26.
//

import ArgumentParser
import Digit
import Foundation

package struct StrokeOption: ParsableArguments, Sendable {
    // MARK: - Property
    @Option(parsing: .unconditional, help: "x,y the gesture starts at") package var from: Point
    @Option(parsing: .unconditional, help: "x,y the gesture ends at") package var to: Point
    
    // MARK: - Initializer
    package init() {}
    
    // MARK: - Public
    package func value(over duration: Double) throws -> Stroke {
        try Stroke(start: from, end: to, duration: duration)
    }
    
    // MARK: - Private
}
