//
//  GesturePathOption.swift
//  DigitCLI
//
//  Created by JSilver on 12/26/26.
//

import ArgumentParser
import Digit
import Foundation

package struct GesturePathOption: ParsableArguments, Sendable {
    // MARK: - Property
    @Option(parsing: .unconditional, help: "x,y it goes down at") package var from: Point
    @Option(parsing: .unconditionalSingleValue, help: "x,y,seconds to move, or seconds to rest (repeatable)")
    package var step: [GestureStep]
    
    // MARK: - Initializer
    package init() {}
    
    // MARK: - Public
    // MARK: - Private
}
