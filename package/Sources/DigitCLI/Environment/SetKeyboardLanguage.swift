//
//  SetKeyboardLanguage.swift
//  DigitCLI
//
//  Created by JSilver on 12/23/26.
//

import ArgumentParser
import Digit
import Foundation

package struct SetKeyboardLanguage: DeviceCommand {
    // MARK: - Property
    package static let configuration = CommandConfiguration(
        commandName: Operation.setKeyboardLanguage.rawValue,
        abstract: "Set the language of the hardware keyboard.",
        discussion: """
            What a key types follows it: with ko, the key r types ㄱ. In a \
            session that connected the hardware keyboard, the app in front \
            follows. Elsewhere an app already running may keep the layout it \
            had until it is launched again. A keyboard the device does not \
            have yet is added to its keyboards.
            """
    )
    
    @OptionGroup package var target: DeviceOption
    @Argument(help: "a BCP 47 language tag, e.g. ko, en-US or zh-Hans") package var language: String
    
    // MARK: - Initializer
    package init() {}
    
    // MARK: - Public
    package func perform(on device: Device) async throws -> Empty {
        try await device.run(try SetKeyboardLanguageOperator(language))
        
        return Empty()
    }
    
    // MARK: - Private
}
