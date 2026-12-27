//
//  SessionInterpreterTests.swift
//  DigitCLITests
//
//  Created by JSilver on 11/10/26.
//

@testable import Digit
@testable import DigitCLI
import Foundation
import Testing

@Suite("A session reads each line as a command for the device it holds")
struct SessionInterpreterTests {
    /// Fails a tap, in a task cancelled by then where it is stopping.
    private final class FailingBackend: DeviceBackend, Sendable {
        // MARK: - Property
        let info = DeviceInfo(udid: "UDID", name: "stub", osVersion: "iOS 27.0", state: .booted)
        
        var dispatchTable: DispatchTable { DispatchTable([.perform(tap)]) }
        
        private let failure: DigitError
        private let isStopping: Bool
        
        // MARK: - Initializer
        init(failure: DigitError, isStopping: Bool) {
            self.failure = failure
            self.isStopping = isStopping
        }
        
        // MARK: - Public
        func supports(_: Digit.Operation) async throws -> Bool { true }
        
        // MARK: - Private
        private func tap(_: TapOperator) throws {
            if isStopping { withUnsafeCurrentTask { task in task?.cancel() } }
            
            throw failure
        }
    }
    
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("a line is the command it names, for the session's device")
    func lineIsItsCommand() throws {
        // Given
        let sut = SessionInterpreter(udid: "UDID")
        
        // When
        let command = try sut.command(Data("tap --point 200,400".utf8))
        
        // Then
        let tap = try #require(command as? Tap)
        
        #expect(tap.target.udid == "UDID")
        #expect(tap.point.x == 200)
        #expect(tap.point.y == 400)
    }
    
    @Test("a blank line is no command")
    func blankLineIsNoCommand() throws {
        // Given
        let sut = SessionInterpreter(udid: "UDID")
        
        // When
        let command = try sut.command(Data("   ".utf8))
        
        // Then
        #expect(command == nil)
    }
    
    @Test("a line the session cannot take is the line's fault", arguments: [
        "fly --to moon",
        "tap --point nowhere",
        "tap --point 1,2 --udid OTHER",
        "set-hinge-angle -1",
        "boot"
    ])
    func refusedLineIsArgumentRefused(_ line: String) {
        // Given
        let sut = SessionInterpreter(udid: "UDID")
        
        // When
        let refusal = #expect(throws: SessionFailure.self) { _ = try sut.command(Data(line.utf8)) }
        
        // Then
        #expect(refusal?.kind == .argumentRefused)
    }
    
    @Test("a session carries every command that does one thing to a device, and no other")
    func theCommandsASessionCarries() throws {
        // Given
        let left: Set<String> = [
            "list", "resolve", "lock-path", "create", "clone", "delete", "boot", "shutdown", "reboot", "erase",
            "record-video", "record-log", "stream-video", "record-input", "session"
        ]
        let carried: Set<String> = [
            "capabilities", "permissions", "request-permission", "install-app", "uninstall-app", "launch-app", "activate-app", "terminate-app", "app-state",
            "list-apps", "app-container", "app-groups", "push-notification", "open-url", "list-windows", "list-menu",
            "choose-menu", "describe-ui", "describe-screen", "click", "drag-pointer", "scroll", "insert-text", "perform-action",
            "screenshot", "tap", "long-press", "swipe", "drag", "two-finger-drag", "gesture", "touch", "type-text", "press-key", "key",
            "press-button", "long-press-button", "button", "release-input", "move-slider", "respond-biometric",
            "set-appearance", "set-content-size", "set-contrast", "set-privacy", "set-location", "set-status-bar",
            "set-orientation", "set-hinge", "hinge-angle", "set-hinge-angle", "set-hardware-keyboard", "set-keyboard-language", "app-accessibility",
            "set-app-accessibility", "add-media", "add-certificate", "reset-keychain", "read-pasteboard", "set-pasteboard"
        ]
        let sut = SessionInterpreter(udid: "UDID")
        let commands = Set(DeviceGroup.configuration.subcommands.compactMap { command in command.configuration.commandName })
        
        // When
        let refusal = #expect(throws: SessionFailure.self) { _ = try sut.command(Data("fly".utf8)) }
        let detail = try #require(refusal).detail
        let told = detail.components(separatedBy: "These are: ").last?.components(separatedBy: ", ") ?? []
        
        // Then
        #expect(Set(told) == carried)
        #expect(commands == carried.union(left))
    }
    
    @Test("a line the end of the session stopped is answered by nothing, and one that was refused or failed by why", arguments: [
        (DigitError.interrupted, true, nil),
        (DigitError.commandFailed(command: "tap", message: "the connection closed"), true, nil),
        (DigitError.outOfPhase(reason: "a touch is already down"), true, .argumentRefused),
        (DigitError.commandFailed(command: "tap", message: "none"), false, .deviceRefused)
    ] as [(DigitError, Bool, SessionFailure.Kind?)])
    func stoppedLineIsNotAnswered(_ failure: DigitError, _ isStopped: Bool, _ expected: SessionFailure.Kind?) async throws {
        // Given
        let sut = SessionInterpreter(udid: "UDID")
        let command = try #require(try sut.command(Data("tap --point 200,400".utf8)))
        let device = Device(backend: FailingBackend(failure: failure, isStopping: isStopped))
        
        // When
        let performing = Task { await sut.perform(command, on: device) }
        let reply = await performing.value
        
        // Then
        guard case let .error(told)? = reply else {
            #expect(reply == nil)
            #expect(expected == nil)
            
            return
        }
        #expect(told.kind == expected)
    }
    
    // MARK: - Public
    // MARK: - Private
}
