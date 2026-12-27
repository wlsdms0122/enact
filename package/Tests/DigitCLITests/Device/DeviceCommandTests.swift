//
//  DeviceCommandTests.swift
//  DigitCLITests
//
//  Created by JSilver on 11/10/26.
//

@testable import Digit
@testable import DigitCLI
import Foundation
import os
import Testing

@Suite("A device command takes standard input in reading, never in performing")
struct DeviceCommandTests {
    /// Holds a long press for as long as it is asked, and notes what reached it.
    private final class LongPressBackend: DeviceBackend, Sendable {
        // MARK: - Property
        let info = DeviceInfo(udid: "STUB", name: "stub", osVersion: "iOS 27.0", state: .booted)
        
        var dispatchTable: DispatchTable {
            DispatchTable([.perform(longPress), .perform(release)])
        }
        
        var reached: [Digit.Operation] { noted.withLock { noted in noted } }
        
        private let noted = OSAllocatedUnfairLock(initialState: [Digit.Operation]())
        
        // MARK: - Initializer
        // MARK: - Public
        func supports(_: Digit.Operation) async throws -> Bool { true }
        
        // MARK: - Private
        private func longPress(_ operation: LongPressOperator) async throws {
            noted.withLock { noted in noted.append(.longPress) }
            
            try await Task.sleep(for: .seconds(operation.duration))
        }
        
        private func release(_: ReleaseInputOperator) {
            noted.withLock { noted in noted.append(.releaseInput) }
        }
    }
    
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("a command that would read - is refused where standard input is a session's lines", arguments: [
        ["--udid", "UDID", "-"],
        ["--udid", "UDID", "--bundle-id", "com.example", "--payload", "-"]
    ])
    func dashIsRefusedInASession(_ arguments: [String]) throws {
        // Given
        let sut: any DeviceCommand = arguments.contains("--payload")
            ? try PushNotification.parse(arguments)
            : try SetPasteboard.parse(arguments)
        
        // When / Then
        #expect(throws: (any Error).self) { _ = try sut.reading(.taken) }
    }
    
    @Test("a command given its text on the line reads nothing")
    func textOnTheLineIsKept() throws {
        // Given
        let sut = try SetPasteboard.parse(["--udid", "UDID", "hello"])
        
        // When
        let read = try sut.reading(.taken)
        
        // Then
        #expect(read.text == "hello")
    }
    
    @Test("an operation is told from a question about the device, for which no program is started again")
    func tellsAnOperation() {
        // Given
        // When / Then
        #expect(Click.isOperation && Screenshot.isOperation && LaunchApp.isOperation)
        #expect(!Capabilities.isOperation)
    }
    
    @Test("a command that is stopped is cancelled, and lets go of what is down before it ends")
    func stoppedCommandReleases() async throws {
        // Given
        let backend = LongPressBackend()
        let sut = try LongPress.parse(["--udid", "STUB", "--point", "1,2", "--duration", "60"])
        
        // When
        let error = await #expect(throws: DigitError.self) {
            _ = try await sut.answer(on: Device(backend: backend)) {
                while !backend.reached.contains(.longPress) { await Task.yield() }
            }
        }
        
        // Then
        guard case .interrupted? = error else {
            Issue.record("\(String(describing: error)) is not an interruption")
            
            return
        }
        #expect(backend.reached == [.longPress, .releaseInput])
    }
    
    // MARK: - Public
    // MARK: - Private
}
