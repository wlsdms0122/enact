//
//  Screenshot.swift
//  DigitCLI
//
//  Created by JSilver on 8/16/26.
//

import ArgumentParser
import Digit
import Foundation

struct Screenshot: DeviceCommand {
    // MARK: - Property
    static let configuration = CommandConfiguration(
        commandName: Operation.screenshot.rawValue,
        abstract: "Capture the screen, or one window of a Mac, to a file."
    )
    
    @OptionGroup var target: DeviceOption
    @Option(help: "number of the window, on a Mac") var window: Int?
    @Option(help: "file to write") var output: String
    @Option(help: "png or jpeg") var format: ImageFormat = .png
    
    // MARK: - Initializer
    // MARK: - Public
    func perform(on device: Device) async throws -> Empty {
        try OutputFile(path: output).refuseUnwritable()
        
        let image = try await device.run(ScreenshotOperator(window: window, format: format))
        
        try image.write(to: URL(fileURLWithPath: output))
        
        return Empty()
    }
    
    // MARK: - Private
}
