//
//  ListWindows.swift
//  DigitCLI
//
//  Created by JSilver on 12/25/26.
//

import ArgumentParser
import Digit
import Foundation

struct ListWindows: DeviceCommand {
    // MARK: - Property
    static let configuration = CommandConfiguration(
        commandName: Operation.listWindows.rawValue,
        abstract: "List the windows of a Mac, with the number that names each.",
        discussion: """
            The windows a display shows come first, from the front to the back. \
            The number is what --window takes. One marked key is where its app \
            sends the keys it is given, which are the person's only while the \
            app is in front.
            """
    )
    
    @OptionGroup var target: DeviceOption
    @Option(name: .customLong("bundle-id"), help: "bundle identifier of the one app to list")
    var bundleID: String?
    @OptionGroup var output: OutputOption
    
    // MARK: - Initializer
    // MARK: - Public
    func perform(on device: Device) async throws -> [Window] {
        try await device.run(ListWindowsOperator(bundleID: bundleID))
    }
    
    func show(_ answer: [Window]) throws {
        try output.emit(answer) { plain(answer) }
    }
    
    // MARK: - Private
    private func plain(_ windows: [Window]) -> String {
        TerminalTable().render(
            windows.map { window in
                [
                    "\(window.number)",
                    window.bundleID ?? "-",
                    "\(window.frame.width)x\(window.frame.height)",
                    window.isMinimized ? "minimized" : window.isShown ? "shown" : "not shown",
                    window.isKeyWindow ? "key" : "-",
                    window.title ?? ""
                ]
            }
        )
    }
}
