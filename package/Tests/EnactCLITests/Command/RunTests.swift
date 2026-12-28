//
//  RunTests.swift
//  EnactCLITests
//
//  Created by JSilver on 10/31/26.
//

@testable import Enact
@testable import EnactCLI
import Foundation
import Testing

@Suite("run reads each input once, and says whether it did what it was asked")
struct RunTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("inputs are read by name, as their text")
    func inputsAreReadByName() throws {
        // Given
        let sut = try [given("pin=0412"), given("q=a=b")]
        
        // When
        let read = try Run.read(sut)
        
        // Then
        #expect(read == ["pin": "0412", "q": "a=b"])
    }
    
    @Test("a name given twice is refused", arguments: [["pin=111111", "pin=999999"], ["pin=1", "pin=1"]])
    func aNameGivenTwiceIsRefused(_ written: [String]) throws {
        // Given
        let sut = try written.map(given)
        
        // When / Then
        #expect(throws: (any Error).self) { try Run.read(sut) }
    }
    
    @Test("an input takes one value, so the scenario may be written after it", arguments: [
        ["--input", "user=me", "Login", "--path", "flows"],
        ["--input=user=me", "Login", "--path", "flows"],
        ["Login", "--path", "flows", "--input", "user=me"]
    ])
    func anInputTakesOneValue(_ arguments: [String]) throws {
        // Given
        // When
        let sut = try Run.parse(arguments + ["--udid", "booted"])
        
        // Then
        #expect(sut.scenario.scenario == "Login")
        #expect(try Run.read(sut.inputs) == ["user": "me"])
    }
    
    @Test("an input is given as often as there are inputs")
    func anInputIsRepeated() throws {
        // Given
        // When
        let sut = try Run.parse(["--input", "user=me", "--input", "pin=-1", "Login", "--udid", "booted"])
        
        // Then
        #expect(try Run.read(sut.inputs) == ["user": "me", "pin": "-1"])
    }
    
    @Test("a run succeeded where it completed, nothing failed and no record was lost", arguments: [
        (.completed, [], nil, true),
        (.completed, ["pay"], nil, false),
        (.completed, [], "no room", false),
        (.aborted, ["pay"], nil, false),
        (.aborted, [], nil, false),
        (.refused, [], nil, false)
    ] as [(Report.Outcome, [String], String?, Bool)])
    func aRunSucceeded(_ outcome: Report.Outcome, _ failures: [String], _ lost: String?, _ succeeded: Bool) {
        // Given
        var report = Report(
            scenario: "Pay",
            device: "d",
            outcome: outcome,
            failures: failures,
            durationMs: 1,
            steps: [],
            result: nil,
            recordings: []
        )
        
        report.lostReport = lost
        
        // When / Then
        #expect(Run.succeeded(report) == succeeded)
    }
    
    // MARK: - Public
    // MARK: - Private
    private func given(_ argument: String) throws -> Input {
        try #require(Input(argument: argument))
    }
}
