//
//  ResponsibleProcessTests.swift
//  DigitTests
//
//  Created by JSilver on 12/25/26.
//

@testable import Digit
import Foundation
import Testing

@MainActor
@Suite("A program that acts on the Mac is started once more, responsible for itself")
struct ResponsibleProcessTests {
    private final class Replacement {
        // MARK: - Property
        var program: String?
        var arguments: [String] = []
        var environment: [String: String] = [:]
        
        // MARK: - Initializer
        // MARK: - Public
        // MARK: - Private
    }
    
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("it is started with its own arguments and environment, marked with its process", arguments: [
        [:],
        [ResponsibleProcess.marker: "41"]
    ])
    func startsOnceMore(_ marked: [String: String]) throws {
        // Given
        let replacement = Replacement()
        let sut = ResponsibleProcess(process: 42, environment: marked.merging(["PATH": "/bin"]) { one, _ in one }) {
            replacement.program = $0
            replacement.arguments = $1
            replacement.environment = $2
        }
        
        // When
        try sut.become(program: "/bin/enact", arguments: ["enact", "device", "a b"])
        
        // Then
        #expect(replacement.program == "/bin/enact")
        #expect(replacement.arguments == ["enact", "device", "a b"])
        #expect(replacement.environment == ["PATH": "/bin", ResponsibleProcess.marker: "42"])
    }
    
    @Test("the process it was started in goes on")
    func goesOnOnceStarted() throws {
        // Given
        let replacement = Replacement()
        let sut = ResponsibleProcess(process: 42, environment: [ResponsibleProcess.marker: "42"]) { program, _, _ in
            replacement.program = program
        }
        
        // When
        try sut.become(program: "/bin/enact", arguments: ["enact"])
        
        // Then
        #expect(replacement.program == nil)
    }
    
    // MARK: - Public
    // MARK: - Private
}
