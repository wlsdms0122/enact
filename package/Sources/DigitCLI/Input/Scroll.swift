//
//  Scroll.swift
//  DigitCLI
//
//  Created by JSilver on 12/25/26.
//

import ArgumentParser
import Digit
import Foundation

struct Scroll: DeviceCommand {
    // MARK: - Property
    static let configuration = CommandConfiguration(
        commandName: Operation.scroll.rawValue,
        abstract: "Turn the wheel over a point of a window of a Mac.",
        discussion: """
            --by 0,200 asks for what is 200 points below what is shown, and \
            --by 200,0 for what is to its right.
            """
    )
    
    @OptionGroup var target: DeviceOption
    @Option(help: "number of the window") var window: Int
    @Option(parsing: .unconditional, help: "x,y in the window to scroll at") var point: Point
    @Option(parsing: .unconditional, help: "dx,dy in whole points") var by: ScrollDelta
    @Option(name: .customLong("modifier"), help: "shift, control, option or command (repeatable)")
    var modifiers: [Modifier] = []
    
    // MARK: - Initializer
    // MARK: - Public
    func perform(on device: Device) async throws -> Empty {
        try await device.run(ScrollOperator(window: window, at: point, dx: by.dx, dy: by.dy, modifiers: modifiers))
        
        return Empty()
    }
    
    // MARK: - Private
}
