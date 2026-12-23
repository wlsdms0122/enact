//
//  Key.swift
//  DigitCLI
//
//  Created by JSilver on 12/23/26.
//

import ArgumentParser
import Digit
import Foundation

package struct Key: DeviceCommand {
    // MARK: - Property
    package static let configuration = CommandConfiguration(
        commandName: Operation.key.rawValue,
        abstract: "Hold a hardware key down, or let it go.",
        discussion: """
            For a session, which keeps the key down from one line to the next. \
            The key is named as press-key names one, or is one held for \
            another: shift, control, option or command, or right-shift and the \
            others on the right. A name that takes shift, as A or !, is two \
            keys and is refused.
            
            A key already down is refused another down, and one that is not \
            down an up. A key still down when the session ends, or when this \
            command run on its own ends, is let go.
            """
    )
    
    @OptionGroup package var target: DeviceOption
    @Option(help: "down or up") package var phase: PressPhase
    @Option(help: "the key") package var key: String
    
    // MARK: - Initializer
    package init() {}
    
    // MARK: - Public
    package func perform(on device: Device) async throws -> Empty {
        try await device.run(try KeyOperator(phase, named: key))
        
        return Empty()
    }
    
    // MARK: - Private
}
