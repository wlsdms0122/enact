//
//  EnactCommand.swift
//  EnactCLITests
//
//  Created by JSilver on 12/24/26.
//

import Foundation

// The command as a shell runs it, the executable built beside the tests.
struct EnactCommand {
    struct Ending {
        // MARK: - Property
        let status: Int32
        let output: String
        let error: String
        
        // MARK: - Initializer
        // MARK: - Public
        // MARK: - Private
    }
    
    private final class Built {}
    
    // MARK: - Property
    private var executable: URL {
        Bundle(for: Built.self).bundleURL.deletingLastPathComponent().appendingPathComponent("enact")
    }
    
    // MARK: - Initializer
    // MARK: - Public
    // Carries it out to its end, in a folder, with this on standard input and these in
    // its environment beside the ones of the tests.
    func run(
        _ arguments: [String],
        in folder: URL? = nil,
        input: Data = Data(),
        environment: [String: String] = [:]
    ) throws -> Ending {
        let (process, given, output, error) = (Process(), Pipe(), Pipe(), Pipe())
        
        process.currentDirectoryURL = folder
        process.environment = ProcessInfo.processInfo.environment.merging(environment) { _, given in given }
        process.executableURL = executable
        process.arguments = arguments
        process.standardInput = given
        process.standardOutput = output
        process.standardError = error
        try process.run()
        try given.fileHandleForWriting.write(contentsOf: input)
        try given.fileHandleForWriting.close()
        
        let (said, told) = (output.fileHandleForReading.readDataToEndOfFile(), error.fileHandleForReading.readDataToEndOfFile())
        
        process.waitUntilExit()
        
        return Ending(
            status: process.terminationStatus,
            output: String(decoding: said, as: UTF8.self),
            error: String(decoding: told, as: UTF8.self)
        )
    }
    
    // Leaves it reading a standard input that does not close, and gives how it
    // ended once signalled, nil where it had not within the seconds given.
    func run(_ arguments: [String], signalled signal: Int32, within seconds: Double) async throws -> Process.TerminationReason? {
        let (process, given) = (Process(), Pipe())
        
        process.executableURL = executable
        process.arguments = arguments
        process.standardInput = given
        process.standardOutput = FileHandle.nullDevice
        process.standardError = FileHandle.nullDevice
        try process.run()
        try await Task.sleep(for: .seconds(1))
        kill(process.processIdentifier, signal)
        
        let deadline = Date().addingTimeInterval(seconds)
        
        while process.isRunning, Date() < deadline { try await Task.sleep(for: .milliseconds(50)) }
        
        guard !process.isRunning else {
            kill(process.processIdentifier, SIGKILL)
            process.waitUntilExit()
            
            return nil
        }
        
        try given.fileHandleForWriting.close()
        
        return process.terminationReason
    }
    
    // MARK: - Private
}
