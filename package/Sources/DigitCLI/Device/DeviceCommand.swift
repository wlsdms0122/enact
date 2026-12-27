//
//  DeviceCommand.swift
//  DigitCLI
//
//  Created by JSilver on 11/10/26.
//

import ArgumentParser
import Digit
import Foundation

/// A command that does one thing to the device it names, so a session that
/// already holds the device does it without opening the device again. Its
/// answer is what a session prints for it, and what it shows is what it prints
/// run on its own. What it takes from standard input it takes in reading, before
/// it performs, since a session's standard input is the session's own.
package protocol DeviceCommand: AsyncParsableCommand, Sendable {
    associatedtype Answer: Encodable & Sendable
    
    /// Whether it comes to the permissions of this program, and not only to the device.
    static var looksAtPermissions: Bool { get }
    
    var target: DeviceOption { get }
    
    func reading(_ input: StandardInput) throws -> Self
    func perform(on device: Device) async throws -> Answer
    func show(_ answer: Answer) throws
}

extension DeviceCommand {
    /// Whether it is an operation of the device, and not a question about the device.
    static var isOperation: Bool {
        configuration.commandName.flatMap(Operation.init(rawValue:)) != nil
    }
    
    package static var looksAtPermissions: Bool { isOperation }
    
    package func run() async throws {
        if Self.looksAtPermissions { try await target.becomeResponsible() }
        
        SignalWaiter.restoreDefaults()
        
        let command = try reading(StandardInput())
        
        let device = try target.device()
        let signals = SignalWaiter()
        defer { signals.disarm() }
        
        // A second signal ends the process where the operation does not end.
        let answer = try await command.answer(on: device) {
            await signals.wait()
            
            if signals.hasArrived { signals.disarm(endingAtNext: true) }
        }
        
        try command.show(answer)
    }
    
    /// What the command answers, cancelled once `stopped` returns. What it left down is
    /// let go of before either is told.
    func answer(on device: Device, until stopped: @escaping @Sendable () async -> Void) async throws -> Answer {
        let performing = Task {
            try await device.releasingInput { try await perform(on: device) }
        }
        let stopping = Task {
            await stopped()
            performing.cancel()
        }
        defer { stopping.cancel() }
        
        return try await withTaskCancellationHandler {
            try await performing.value
        } onCancel: {
            performing.cancel()
        }
    }
    
    package func reading(_: StandardInput) throws -> Self { self }
}

extension DeviceCommand where Answer == Empty {
    package func show(_: Empty) {}
}
