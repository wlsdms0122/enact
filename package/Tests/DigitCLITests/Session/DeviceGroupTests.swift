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
    
    @Test("a command stands among those of a simulator exactly where the Mac does not do it")
    func commandsStandWithTheirDevice() async throws {
        // Given
        let ofMac = Set(try await DeviceSet().open(udid: "mac").capabilities().map(\.rawValue))
        let sut = DeviceGroup.configuration
        let ofSimulator = try #require(sut.groupedSubcommands.first { group in group.name == "Simulator" }).subcommands
        
        // When
        let names = Set(ofSimulator.compactMap { command in command.configuration.commandName })
        let others = Set(sut.subcommands.compactMap { command in command.configuration.commandName }).subtracting(names)
        
        // Then
        #expect(names.isDisjoint(with: ofMac))
        #expect(others.compactMap(Digit.Operation.init(rawValue:)).allSatisfy { operation in ofMac.contains(operation.rawValue) })
    }
    
    // MARK: - Public
    // MARK: - Private
}
