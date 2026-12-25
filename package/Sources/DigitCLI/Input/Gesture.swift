//
//  Gesture.swift
//  DigitCLI
//
//  Created by JSilver on 12/24/26.
//

import ArgumentParser
import Digit
import Foundation

package struct Gesture: DeviceCommand {
    // MARK: - Property
    package static let configuration = CommandConfiguration(
        commandName: Operation.gesture.rawValue,
        abstract: "Move a finger through any number of steps.",
        discussion: """
            The finger goes down at --from, takes each --step in order, and \
            lifts right after the last. A step x,y,seconds moves it there over \
            that time, and a step of seconds alone rests it where it is.
            
            A rest at the end lets go of what is dragged where it is. Without \
            one, content that scrolls goes on after the finger.
            """
    )
    
    @OptionGroup package var target: DeviceOption
    @OptionGroup package var path: GesturePathOption
    
    // MARK: - Initializer
    package init() {}
    
    // MARK: - Public
    package func `operator`() throws -> GestureOperator {
        try GestureOperator(from: path.from, steps: path.step)
    }
    
    package func perform(on device: Device) async throws -> Empty {
        try await device.run(`operator`())
        
        return Empty()
    }
    
    // MARK: - Private
}
