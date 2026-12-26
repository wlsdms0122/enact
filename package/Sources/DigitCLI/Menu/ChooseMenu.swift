//
//  ChooseMenu.swift
//  DigitCLI
//
//  Created by JSilver on 12/25/26.
//

import ArgumentParser
import Digit
import Foundation

struct ChooseMenu: DeviceCommand {
    // MARK: - Property
    static let configuration = CommandConfiguration(
        commandName: Operation.chooseMenu.rawValue,
        abstract: "Choose an item of an app's menus on a Mac.",
        discussion: "The item is named by the titles that lead to it: File Export PDF…"
    )
    
    @OptionGroup var target: DeviceOption
    @Option(name: .customLong("bundle-id"), help: "bundle identifier") var bundleID: String
    @Argument(help: "titles from the menu in the menu bar to the item") var titles: [String] = []
    
    // MARK: - Initializer
    // MARK: - Public
    func perform(on device: Device) async throws -> Empty {
        try await device.run(ChooseMenuOperator(bundleID: bundleID, path: titles))
        
        return Empty()
    }
    
    // MARK: - Private
}
