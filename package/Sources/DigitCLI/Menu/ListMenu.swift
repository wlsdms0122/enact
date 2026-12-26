//
//  ListMenu.swift
//  DigitCLI
//
//  Created by JSilver on 12/25/26.
//

import ArgumentParser
import Digit
import Foundation

struct ListMenu: DeviceCommand {
    // MARK: - Property
    static let configuration = CommandConfiguration(
        commandName: Operation.listMenu.rawValue,
        abstract: "List what an app of a Mac has in its menus.",
        discussion: """
            Each line is the titles that lead to one item, as choose-menu takes them, \
            and in brackets what it is marked with and whether it is disabled.
            """
    )
    
    @OptionGroup var target: DeviceOption
    @Option(name: .customLong("bundle-id"), help: "bundle identifier") var bundleID: String
    @OptionGroup var output: OutputOption
    
    // MARK: - Initializer
    // MARK: - Public
    func perform(on device: Device) async throws -> [MenuItem] {
        try await device.run(ListMenuOperator(bundleID: bundleID))
    }
    
    func show(_ answer: [MenuItem]) throws {
        try output.emit(answer) { answer.map(plain).joined(separator: "\n") }
    }
    
    // MARK: - Private
    private func plain(_ item: MenuItem) -> String {
        item.path.joined(separator: " > ")
            + (item.mark.map { mark in "  [\(mark)]" } ?? "")
            + (item.isEnabled ? "" : "  [disabled]")
    }
}
