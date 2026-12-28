//
//  EnactCLI.swift
//  EnactCLI
//
//  Created by JSilver on 8/16/26.
//

import ArgumentParser
import DigitCLI
import Foundation

@main
struct EnactCLI: AsyncParsableCommand {
    // MARK: - Property
    static let configuration = CommandConfiguration(
        commandName: "enact",
        abstract: "Carry out scenarios on a device, and the device operations they are made of.",
        version: packageVersion,
        subcommands: [Run.self, Eval.self, Draft.self, Check.self, Graph.self, ListLibrary.self, DeviceGroup.self]
    )
    
    // MARK: - Initializer
    // MARK: - Public
    static func main() async {
        var command: any ParsableCommand
        
        do {
            command = try parseAsRoot()
        } catch {
            exit(withError: error)
        }
        
        do {
            if var command = command as? any AsyncParsableCommand {
                try await command.run()
            } else {
                try command.run()
            }
        } catch {
            guard let refusal = Self.refusal(in: error) else { exit(withError: error) }
            
            // The parser would show the usage of the root under it, which is not the command's.
            FileHandle.standardError.write(Data("Error: \(refusal)\n".utf8))
            exit(withError: ExitCode.validationFailure)
        }
    }
    
    /// A refusal of what the command line gave, which ends the process as a line that does
    /// not read, whichever command it comes from. Nil for any other error.
    static func refusal(in error: any Error) -> ValidationError? {
        error as? ValidationError ?? ValidationError(refusing: error)
    }
    
    // MARK: - Private
}
