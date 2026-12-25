//
//  MacApplicationTests.swift
//  DigitTests
//
//  Created by JSilver on 12/25/26.
//

import Foundation
import Testing
@testable import Digit

@Suite("Applications of a Mac are started behind and asked to quit")
struct MacApplicationTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("a launch asks every process to quit, and then starts a new one behind")
    func launchesAnew() async throws {
        // Given
        let stage = stage()
        
        // When
        let process = try await stage.device().run(
            LaunchAppOperator(bundleID: "com.one", arguments: ["-x"], environment: ["A": "1"], locale: "en_US", language: "ko")
        )
        
        // Then
        #expect(process == 900)
        #expect(stage.quits == [1, 2])
        #expect(stage.launches == [
            AppLaunch(
                arguments: ["-x", "-AppleLocale", "en_US", "-AppleLanguages", "(ko)"],
                environment: ["A": "1"],
                isActivating: false,
                isNew: true
            )
        ])
    }
    
    @Test("an application that does not quit is left running, and nothing is launched")
    func leavesAStubbornOne() async {
        // Given
        let stage = stage()
        stage.stubborn = [2]
        let sut = MacApplication(workspace: stage, quitLimit: .milliseconds(50))
        let device = Device(backend: TableBackend(implementations: sut.implementations))
        
        // When
        let launch = await #expect(throws: DigitError.self) { _ = try await device.run(LaunchAppOperator(bundleID: "com.one")) }
        let end = await #expect(throws: DigitError.self) { try await device.run(TerminateAppOperator(bundleID: "com.one")) }
        
        // Then
        #expect(launch?.refusesArgument == false)
        #expect(end?.refusesArgument == false)
        #expect(stage.launches.isEmpty)
    }
    
    @Test("one that is not there is not launched, and one that is not running is ended already")
    func knowsWhatIsNotThere() async throws {
        // Given
        let stage = MacStage()
        let sut = stage.device()
        
        // When / Then
        await #expect(throws: DigitError.self) { _ = try await sut.run(LaunchAppOperator(bundleID: "com.none")) }
        await #expect(throws: DigitError.self) { _ = try await sut.run(ActivateAppOperator(bundleID: "com.none")) }
        try await sut.run(TerminateAppOperator(bundleID: "com.none"))
        #expect(try await sut.run(AppStateOperator(bundleID: "com.none")) == .notRunning)
        #expect(stage.quits.isEmpty && stage.launches.isEmpty)
    }
    
    @Test("activating brings the one that runs to the front as it is")
    func activates() async throws {
        // Given
        let stage = stage()
        
        // When
        _ = try await stage.device().run(ActivateAppOperator(bundleID: "com.one"))
        
        // Then
        #expect(stage.quits.isEmpty)
        #expect(stage.launches == [AppLaunch(arguments: [], environment: [:], isActivating: true, isNew: false)])
    }
    
    @Test("the state is of the process launched last", arguments: [
        (1, .foreground), (2, .background), (3, .background)
    ] as [(Int32, AppState)])
    func statesTheLatest(_ front: Int32, _ expected: AppState) async throws {
        // Given
        let stage = stage()
        stage.frontProcess = front
        
        // When / Then
        #expect(try await stage.device().run(AppStateOperator(bundleID: "com.one")) == expected)
    }
    
    // MARK: - Private
    // An application of two processes, the first of them launched last.
    private func stage() -> MacStage {
        let stage = MacStage()
        
        stage.locations = ["com.one": URL(fileURLWithPath: "/Applications/One.app")]
        stage.processes = [
            "com.one": [
                RunningProcess(identifier: 1, launched: Date(timeIntervalSince1970: 20)),
                RunningProcess(identifier: 2, launched: Date(timeIntervalSince1970: 10))
            ]
        ]
        
        return stage
    }
}
