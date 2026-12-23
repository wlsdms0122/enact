//
//  TwoFingerDrag.swift
//  DigitCLI
//
//  Created by JSilver on 12/23/26.
//

import ArgumentParser
import Digit
import Foundation

package struct TwoFingerDrag: DeviceCommand {
    // MARK: - Property
    package static let configuration = CommandConfiguration(
        commandName: Operation.twoFingerDrag.rawValue,
        abstract: "Drag two fingers at once, each between two points.",
        discussion: """
            Both go down together, move over the same time and lift together at \
            rest: a pinch or a spread where they near or part, a rotation where \
            they turn about each other, a scroll where they go one way.
            """
    )
    
    @OptionGroup package var target: DeviceOption
    @Option(parsing: .unconditional, help: "x,y the first finger starts at") package var from: Point
    @Option(parsing: .unconditional, help: "x,y the first finger ends at") package var to: Point
    @Option(name: .customLong("second-from"), parsing: .unconditional, help: "x,y the second finger starts at")
    package var secondFrom: Point
    @Option(name: .customLong("second-to"), parsing: .unconditional, help: "x,y the second finger ends at")
    package var secondTo: Point
    @Option(help: "how long the gesture takes") package var duration: Double = 0.5
    
    // MARK: - Initializer
    package init() {}
    
    // MARK: - Public
    package func `operator`() throws -> TwoFingerDragOperator {
        try TwoFingerDragOperator(
            FingerPath(start: from, end: to),
            FingerPath(start: secondFrom, end: secondTo),
            duration: duration
        )
    }
    
    package func perform(on device: Device) async throws -> Empty {
        try await device.run(`operator`())
        
        return Empty()
    }
    
    // MARK: - Private
}
