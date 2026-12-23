//
//  DraftOperationTests.swift
//  EnactCLITests
//
//  Created by JSilver on 11/10/26.
//

import Foundation
import Testing
@testable import DigitCLI
@testable import EnactCLI

@Suite("A draft writes what a line does to the device, by the verb that does the same")
struct DraftOperationTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("a line that only reads the device is not written, and what no verb does is a comment")
    func readsAreNotWritten() throws {
        // Given
        let interpreter = SessionInterpreter(udid: "probe")
        
        // When
        let reads = try ["describe-ui", "describe-screen", "app-state --bundle-id a.b"].map { line in
            try DraftOperation(try #require(try interpreter.command(Data(line.utf8))), line: line)
        }
        let typed = try DraftOperation(try #require(try interpreter.command(Data("type-text wifi".utf8))), line: "type-text wifi")
        
        // Then
        #expect(reads.allSatisfy { operation in operation == nil })
        
        guard case let .call(call) = typed else {
            Issue.record("\(String(describing: typed)) is not a call")
            
            return
        }
        
        #expect(call.flow == "{ call: { procedure: type_text, arguments: { text: \"wifi\" } } }")
    }
    
    @Test("the language of the hardware keyboard is the verb that sets it")
    func keyboardLanguageIsAVerb() throws {
        // Given
        let line = "set-keyboard-language ko"
        let command = try #require(try SessionInterpreter(udid: "probe").command(Data(line.utf8)))
        
        // When
        let sut = try DraftOperation(command, line: line)
        
        // Then
        guard case let .call(call) = sut else {
            Issue.record("\(String(describing: sut)) is not a call")
            
            return
        }
        
        #expect(call.flow == "{ call: { procedure: set_keyboard_language, arguments: { language: \"ko\" } } }")
    }
    
    @Test("a status bar given options is set, and one given none is cleared", arguments: [
        ("set-status-bar --time 9:41", "{ call: { procedure: set_status_bar, arguments: { time: \"9:41\" } } }"),
        ("set-status-bar", "{ call: { procedure: clear_status_bar } }")
    ])
    func aStatusBarIsSetOrCleared(_ line: String, _ written: String) throws {
        // Given
        let command = try #require(try SessionInterpreter(udid: "probe").command(Data(line.utf8)))

        // When
        let sut = try DraftOperation(command, line: line)

        // Then
        guard case let .call(call) = sut else {
            Issue.record("\(String(describing: sut)) is not a call")

            return
        }

        #expect(call.flow == written)
    }

    @Test("each phase of what is held is a comment", arguments: [
        "touch --phase down --point 1,2", "touch --phase move --point 1,2", "touch --phase up --point 1,2",
        "key --phase down --key shift", "button --phase down side", "release-input"
    ])
    func aPhaseIsAComment(_ line: String) throws {
        // Given
        let command = try #require(try SessionInterpreter(udid: "probe").command(Data(line.utf8)))
        
        // When
        let sut = try DraftOperation(command, line: line)
        
        // Then
        guard case .comment = sut else {
            Issue.record("\(String(describing: sut)) is not a comment")
            
            return
        }
    }
    
    // MARK: - Private
}
