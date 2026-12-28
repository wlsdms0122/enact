//
//  DeviceGroupTests.swift
//  DigitCLITests
//
//  Created by JSilver on 8/16/26.
//

import ArgumentParser
import Digit
@testable import DigitCLI
import Foundation
import Testing

@Suite("The device group has a command for every operation")
struct DeviceGroupTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("every operation is spelled as a command", arguments: Digit.Operation.allCases)
    func everyOperationHasACommand(operation: Digit.Operation) {
        // Given
        let commands = DeviceGroup.configuration.subcommands.compactMap {
            $0.configuration.commandName
        }
        
        // When / Then
        #expect(commands.contains(operation.rawValue))
    }
    
    @Test("the help of no command names what is built on Digit")
    func theHelpNamesNothingAbove() {
        // Given
        let commands: [any ParsableCommand.Type] = [DeviceGroup.self] + DeviceGroup.configuration.subcommands
        
        for sut in commands {
            // When
            let help = sut.helpMessage(columns: 10_000)
            
            // Then
            #expect(!help.lowercased().contains("scenario"), "\(sut)")
            #expect(!help.contains("enact run"), "\(sut)")
            #expect(!help.contains("enact draft"), "\(sut)")
        }
    }
    
    // MARK: - Public
    // MARK: - Private
}
