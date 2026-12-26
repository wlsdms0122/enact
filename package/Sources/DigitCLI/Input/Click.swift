//
//  Click.swift
//  DigitCLI
//
//  Created by JSilver on 12/25/26.
//

import ArgumentParser
import Digit
import Foundation

struct Click: DeviceCommand {
    // MARK: - Property
    static let configuration = CommandConfiguration(
        commandName: Operation.click.rawValue,
        abstract: "Click a point of a window of a Mac.",
        discussion: "The pointer the person at the Mac sees stays where it is."
    )
    
    @OptionGroup var target: DeviceOption
    @Option(help: "number of the window") var window: Int
    @Option(parsing: .unconditional, help: "x,y in the window to click") var point: Point
    @Option(help: "left, right or middle") var button: PointerButton = .left
    @Option(help: "clicks in a row, 1 to 3") var count: Int = 1
    @Option(name: .customLong("modifier"), help: "shift, control, option or command (repeatable)")
    var modifiers: [Modifier] = []
    
    // MARK: - Initializer
    // MARK: - Public
    func perform(on device: Device) async throws -> Empty {
        try await device.run(
            ClickOperator(window: window, at: point, button: button, count: count, modifiers: modifiers)
        )
        
        return Empty()
    }
    
    // MARK: - Private
}
