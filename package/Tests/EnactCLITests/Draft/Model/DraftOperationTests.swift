//
//  DraftOperationTests.swift
//  EnactCLITests
//
//  Created by JSilver on 11/10/26.
//

@testable import DigitCLI
@testable import Enact
@testable import EnactCLI
import Foundation
import Testing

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
        let reads = try [
            "describe-ui", "describe-screen", "app-state --bundle-id a.b", "hinge-angle", "list-windows", "list-menu --bundle-id a.b"
        ].map { line in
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
    
    @Test("the angle a hinge is set to is the verb that sets it")
    func aHingeAngleIsAVerb() throws {
        // Given
        let line = "set-hinge-angle 90"
        let command = try #require(try SessionInterpreter(udid: "probe").command(Data(line.utf8)))
        
        // When
        let sut = try DraftOperation(command, line: line)
        
        // Then
        guard case let .call(call) = sut else {
            Issue.record("\(String(describing: sut)) is not a call")
            
            return
        }
        
        #expect(call.flow == "{ call: { procedure: set_hinge_angle, arguments: { degrees: 90.0 } } }")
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
    
    @Test("an integer of a payload is written as it is, and a payload with one a scenario's Int does not hold is a comment", arguments: [
        ("9223372036854775807", "id: 9223372036854775807"),
        ("-9223372036854775808", "id: -9223372036854775808"),
        ("9223372036854775808", nil),
        ("18446744073709551615", nil),
        ("-9223372036854775809", nil),
        ("[1, {\"deep\": 123456789012345678901234567890}]", nil),
        ("1.5", "id: 1.5"),
        ("37.774929512345678901", "id: 37.77492951234568")
    ] as [(String, String?)])
    func aPayloadsIntegerIsWrittenAsItIs(_ value: String, _ written: String?) throws {
        // Given
        let line = "push-notification --bundle-id a.b --payload '{\"id\": \(value)}'"
        let command = try #require(try SessionInterpreter(udid: "probe").command(Data(line.utf8)))
        
        // When
        let sut = try #require(try DraftOperation(command, line: line))
        
        // Then
        switch sut {
        case let .call(call):
            #expect(written.map { written in call.flow.contains("{ \(written) }") } == true, "\(call.flow)")
        
        case let .comment(comment):
            #expect(written == nil)
            #expect(comment == "no verb does this: \(line)")
        
        default:
            Issue.record("\(sut) is neither a call nor a comment")
        }
    }
    
    @Test("a payload of every kind of JSON value builds")
    func aPayloadBuilds() async throws {
        // Given
        let payload = #"{"aps": {"alert": "Hi \"you\"\nthere ${x}", "badge": 3}, "none": null, "empty": [], "bare": {}, "mixed": [1, "a", null, 2.5, false, {"true": 1e-7}], "a b": {"ref": "x"}}"#
        let line = "push-notification --bundle-id a.b --payload '\(payload)'"
        let command = try #require(try SessionInterpreter(udid: "probe").command(Data(line.utf8)))
        var draft = ScenarioDraft(for: URL(fileURLWithPath: "/tmp/draft.yaml"))
        
        // When
        draft.write(try #require(try DraftOperation(command, line: line)), seen: nil, hit: nil)
        
        // Then
        #expect(draft.text.contains("procedure: push_notification"))
        _ = try await Engine().check(.source(ScenarioSource(file: "-", text: draft.text)), store: SearchPathStore(roots: []))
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
    
    // MARK: - Public
    // MARK: - Private
}
