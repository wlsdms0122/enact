//
//  DragPointer.swift
//  DigitCLI
//
//  Created by JSilver on 12/25/26.
//

import ArgumentParser
import Digit
import Foundation

struct DragPointer: DeviceCommand {
    // MARK: - Property
    static let configuration = CommandConfiguration(
        commandName: Operation.dragPointer.rawValue,
        abstract: "Drag the pointer between two points of a window of a Mac, a button held.",
        discussion: "Takes 0.5 seconds unless --duration says otherwise."
    )
    
    private static let duration = 0.5
    
    @OptionGroup var target: DeviceOption
    @Option(help: "number of the window") var window: Int
    @OptionGroup var stroke: StrokeOption
    @Option(help: "left, right or middle") var button: PointerButton = .left
    @Option(name: .customLong("modifier"), help: "shift, control, option or command (repeatable)")
    var modifiers: [Modifier] = []
    
    // MARK: - Initializer
    // MARK: - Public
    func perform(on device: Device) async throws -> Empty {
        try await device.run(
            DragPointerOperator(
                window: window,
                stroke.value(default: Self.duration),
                button: button,
                modifiers: modifiers
            )
        )
        
        return Empty()
    }
    
    // MARK: - Private
}
