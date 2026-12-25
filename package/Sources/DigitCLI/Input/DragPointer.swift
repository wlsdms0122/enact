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
        abstract: "Drag the pointer through any number of steps in a window of a Mac, a button held.",
        discussion: """
            The button goes down at --from, the pointer takes each --step in \
            order, and the button lets go right after the last. A step \
            x,y,seconds moves it there over that time, and a step of seconds \
            alone rests it where it is. One step that moves is a straight line.
            
            The steps are those of gesture. Points are of the window, from its \
            top left.
            """
    )
    
    @OptionGroup var target: DeviceOption
    @Option(help: "number of the window") var window: Int
    @OptionGroup var path: GesturePathOption
    @Option(help: "left, right or middle") var button: PointerButton = .left
    @Option(name: .customLong("modifier"), help: "shift, control, option or command (repeatable)")
    var modifiers: [Modifier] = []
    
    // MARK: - Initializer
    // MARK: - Public
    func perform(on device: Device) async throws -> Empty {
        try await device.run(
            DragPointerOperator(
                window: window,
                from: path.from,
                steps: path.step,
                button: button,
                modifiers: modifiers
            )
        )
        
        return Empty()
    }
    
    // MARK: - Private
}
