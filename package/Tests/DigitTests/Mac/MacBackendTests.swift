//
//  MacBackendTests.swift
//  DigitTests
//
//  Created by JSilver on 12/25/26.
//

import Foundation
import Testing
@testable import Digit

@Suite("A Mac does the operations its specification gives it, by the permissions they need")
struct MacBackendTests {
    // MARK: - Property
    private static let supported: Set<Digit.Operation> = [
        .listWindows, .describeUI, .describeScreen, .screenshot, .listMenu, .chooseMenu, .click, .dragPointer, .scroll,
        .pressKey, .insertText, .performAction, .launchApp, .activateApp, .terminateApp, .appState, .listApps, .openURL,
        .setPasteboard, .readPasteboard
    ]
    
    // MARK: - Initializer
    // MARK: - Test
    @Test("it supports these and no other, permitted or not", arguments: [Set(Permission.allCases), []])
    func supportsWhatAMacDoes(_ permitted: Set<Permission>) async throws {
        // Given
        let stage = MacStage()
        stage.permitted = permitted
        let sut = stage.device()
        
        // When / Then
        #expect(try await sut.capabilities() == Self.supported)
    }
    
    @Test("an operation without its permission is refused by the name of each, and nothing is sent", arguments: [
        ([], ["Accessibility", "Screen Recording"]),
        ([.accessibility], ["Screen Recording"]),
        ([.screenRecording], ["Accessibility"])
    ] as [(Set<Permission>, [String])])
    func namesWhatIsMissing(_ permitted: Set<Permission>, _ missing: [String]) async throws {
        // Given
        let stage = MacStage()
        stage.add(window: 7, of: 1)
        stage.permitted = permitted
        let sut = stage.device()
        
        // When
        let refusal = await #expect(throws: DigitError.self) { _ = try await sut.run(ScreenshotOperator(window: 7)) }
        
        // Then
        let error = try #require(refusal)
        
        #expect(!error.refusesArgument)
        for name in ["Accessibility", "Screen Recording"] {
            #expect(error.description.contains(name) == missing.contains(name))
        }
    }
    
    @Test("what a set of operations lacks is told without doing any")
    func tellsWhatIsMissing() {
        // Given
        let stage = MacStage()
        stage.permitted = []
        let sut = stage.device()
        
        // When / Then
        #expect(sut.missingPermissions(for: [.launchApp, .readPasteboard]) == [])
        #expect(sut.missingPermissions(for: [.launchApp, .click]) == [.accessibility])
        #expect(sut.missingPermissions(for: [.screenshot, .click]) == [.accessibility, .screenRecording])
    }
    
    @Test("an operation of the screen without a window is the caller's to correct")
    func needsAWindow() async throws {
        // Given
        let stage = MacStage()
        stage.permitted = []
        let sut = stage.device()
        
        // When
        let refusals = [
            await #expect(throws: DigitError.self) { _ = try await sut.run(DescribeUIOperator()) },
            await #expect(throws: DigitError.self) { _ = try await sut.run(DescribeScreenOperator()) },
            await #expect(throws: DigitError.self) { _ = try await sut.run(ScreenshotOperator()) },
            await #expect(throws: DigitError.self) { try await sut.run(PressKeyOperator(named: "a")) }
        ]
        
        // Then
        #expect(refusals.allSatisfy { refusal in refusal?.refusesArgument == true })
    }
    
    @Test("work on a Mac ends without letting go of anything, having nothing down")
    func releasesNothing() async throws {
        // Given
        let sut = MacStage().device()
        
        // When / Then
        #expect(try await sut.releasingInput { 7 } == 7)
    }
}
