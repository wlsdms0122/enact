//
//  EnactCommand.swift
//  EnactCLITests
//
//  Created by JSilver on 12/24/26.
//

import Foundation

/// The command as a shell runs it, the executable built beside the tests.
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
    /// Carries it out to its end, in a folder, with this on standard input and these in
    /// its environment beside the ones of the tests.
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
    
    /// Leaves it with a standard input that does not close and with nobody reading what it
    /// prints, once it has nothing more to print. Gives how many of the signals it took to
    /// end it and how it ended, nil where they did not. Each but the last is given a second,
    /// and the last is sent until it ends or the seconds are over.
    func run(
        _ arguments: [String],
        startedBy starter: [String] = [],
        input: Data = Data(),
        signalled signals: [Int32],
        within seconds: Double
    ) async throws -> (count: Int, reason: Process.TerminationReason)? {
        let (process, given, output) = (Process(), Pipe(), Pipe())
        let command = starter + [executable.path] + arguments
        
        process.executableURL = URL(fileURLWithPath: command[0])
        process.arguments = Array(command.dropFirst())
        process.standardInput = given
        process.standardOutput = output
        process.standardError = FileHandle.nullDevice
        try process.run()
        try given.fileHandleForWriting.write(contentsOf: input)
        
        if input.isEmpty {
            try await Task.sleep(for: .seconds(1))
        } else {
            try await waitUntilSettled(output, within: seconds)
        }
        
        for (count, signal) in signals.dropLast().enumerated() {
            kill(process.processIdentifier, signal)
            
            let deadline = Date().addingTimeInterval(1)
            
            while process.isRunning, Date() < deadline { try await Task.sleep(for: .milliseconds(50)) }
            
            guard process.isRunning else { return (count + 1, process.terminationReason) }
        }
        
        let deadline = Date().addingTimeInterval(seconds)
        
        while process.isRunning, Date() < deadline {
            kill(process.processIdentifier, signals[signals.count - 1])
            try await Task.sleep(for: .milliseconds(200))
        }
        
        guard !process.isRunning else {
            kill(process.processIdentifier, SIGKILL)
            process.waitUntilExit()
            
            return nil
        }
        
        return (signals.count, process.terminationReason)
    }
    
    // MARK: - Private
    /// Until something waits to be read in the pipe and no more of it comes.
    private func waitUntilSettled(_ pipe: Pipe, within seconds: Double) async throws {
        let deadline = Date().addingTimeInterval(seconds)
        var seen: off_t = 0
        
        while Date() < deadline {
            var status = stat()
            
            // The size of a pipe is what waits in it.
            fstat(pipe.fileHandleForReading.fileDescriptor, &status)
            
            if status.st_size > 0, status.st_size == seen { return }
            
            seen = status.st_size
            try await Task.sleep(for: .milliseconds(300))
        }
    }
}
