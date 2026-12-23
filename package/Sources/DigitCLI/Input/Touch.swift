//
//  Touch.swift
//  DigitCLI
//
//  Created by JSilver on 12/23/26.
//

import ArgumentParser
import Digit
import Foundation

package struct Touch: DeviceCommand {
    // MARK: - Property
    package static let configuration = CommandConfiguration(
        commandName: Operation.touch.rawValue,
        abstract: "Put a finger down, move it, or lift it.",
        discussion: """
            For a session, which keeps the finger down from one line to the \
            next: --phase down, any number of --phase move, then --phase up. A \
            down and a move are answered once they are sent, an up once the \
            device has had time to take it. With --second-point two fingers go \
            down, move and lift together.
            
            A finger that goes down within 20 points of an edge of the screen \
            comes from beyond it, which is how the system's gestures begin: up \
            from the bottom to go home, down from the top for Notification \
            Center.
            
            A move or an up with no touch down is refused, and so is anything \
            else that touches the screen while one is. A finger still down when \
            the session ends, or when this command run on its own ends, is \
            lifted where it was.
            """
    )
    
    @OptionGroup package var target: DeviceOption
    @Option(help: "down, move or up") package var phase: TouchPhase
    @Option(parsing: .unconditional, help: "x,y of the finger") package var point: Point
    @Option(name: .customLong("second-point"), parsing: .unconditional, help: "x,y of a second finger") package var secondPoint: Point?
    
    // MARK: - Initializer
    package init() {}
    
    // MARK: - Public
    package func perform(on device: Device) async throws -> Empty {
        try await device.run(TouchOperator(phase, at: point, and: secondPoint))
        
        return Empty()
    }
    
    // MARK: - Private
}
