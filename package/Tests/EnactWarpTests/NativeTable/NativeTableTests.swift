//
//  NativeTableTests.swift
//  EnactWarpTests
//
//  Created by JSilver on 12/27/26.
//

@testable import Digit
@testable import EnactWarp
import Foundation
import Testing
import Warp
import WarpSyntax

@Suite("The table of the Swift behind the native verbs")
struct NativeTableTests {
    // MARK: - Property
    private static let anything = "{ closure: { parameters: [ one: Enact.Snapshot ], result: true } }"
    
    // MARK: - Initializer
    // MARK: - Test
    @Test("every native the interface declares is carried out by the Swift of its name, and no Swift stands undeclared")
    func everyDeclaredNativeIsCarriedOut() throws {
        // Given
        let declared = try Loader().interface(try TextEncoding().value(from: Library.natives))
        
        // When
        let sut = (effects: Set(try NativeTable().effects().keys), queries: Set(try NativeTable().queries().keys))
        
        // Then
        #expect(sut.effects.isDisjoint(with: sut.queries))
        #expect(sut.effects.union(sut.queries) == Set(declared.procedures.keys))
    }
    
    @Test("a run asks the device for what every verb it can reach asks, through the procedures it calls")
    func aRunAsksWhatItCanReach() async throws {
        // Given
        let sut = try await image(of: """
        uses: [Enact]
        procedures:
          main:
            access: public
            failing: anything
            body:
              - value: { call: { procedure: tap, arguments: { on: \(snapshotLiteral()) } } }
              - value: { call: { procedure: away } }
          away:
            failing: anything
            result: { call: { procedure: swipe, arguments: { direction: { case: up } } } }
          unreached:
            returns: String
            failing: anything
            result: { call: { procedure: screenshot } }
        """)
        
        // When
        let asked = try NativeTable().requests(reachedFrom: entry, in: sut)
        
        // Then
        #expect(asked == [
            DeviceRequest(.tap, on: .screen): ["tap"],
            DeviceRequest(.describeScreen, on: .screen): ["swipe", "tap"],
            DeviceRequest(.describeUI, on: .screen): ["tap"],
            DeviceRequest(.swipe, on: .screen): ["swipe"]
        ])
    }
    
    @Test("what is done to a screen or to a window is asked of the one the verb is for", .serialized, arguments: [
        ("look", nil, .screen),
        ("element_at", "{ at: { struct: { x: 0, y: 0 } } }", .screen),
        ("screenshot", nil, .screen),
        ("press_key", "{ key: a }", .screen),
        ("paste_text", "{ text: a }", .screen),
        ("clear_text", nil, .screen),
        ("wait_for", "{ where: \(anything) }", .screen),
        ("scroll_to", "{ where: \(anything), on: \(snapshotLiteral()), direction: { case: up } }", .screen),
        ("look_at", "{ window: \(windowLiteral) }", .window),
        ("element_in", "{ window: \(windowLiteral), at: { struct: { x: 0, y: 0 } } }", .window),
        ("screenshot_of", "{ window: \(windowLiteral) }", .window),
        ("press_key_in", "{ window: \(windowLiteral), key: a }", .window),
        ("record", "{ body: { closure: { returns: Int, result: 1 } } }", .screen),
        ("record_of", "{ window: \(windowLiteral), body: { closure: { returns: Int, result: 1 } } }", .window),
        ("click", "{ on: \(snapshotLiteral()) }", .window),
        ("perform_action", "{ on: \(snapshotLiteral()), action: Archive }", nil),
        ("wait_for_in", "{ window: \(windowLiteral), where: \(anything) }", .window),
        ("scroll_to_in", "{ where: \(anything), on: \(snapshotLiteral()), direction: { case: up } }", .window)
    ] as [(String, String?, Surface?)])
    func eachVerbAsksOneSurface(_ verb: String, _ arguments: String?, _ expected: Surface?) async throws {
        // Given
        let sut = try await image(of: scenarioFile("""
        failing: anything
        body: [ { value: { call: { procedure: \(verb)\(arguments.map { written in ", arguments: \(written)" } ?? "") } } } ]
        """))
        
        // When
        let asked = try NativeTable().requests(reachedFrom: entry, in: sut).keys
            .filter { request in [.describeUI, .describeScreen, .screenshot, .pressKey, .recordVideo].contains(request.operation) }
        
        // Then
        #expect(Set(asked.map(\.surface)) == [expected])
    }
    
    @Test("a run that drives no device asks it for nothing")
    func aRunWithoutDeviceVerbsAsksNothing() async throws {
        // Given
        let sut = try await image(of: verbCall("sleep", "{ sec: 0, because: nothing }"))
        
        // When / Then
        #expect(try NativeTable().requests(reachedFrom: entry, in: sut).isEmpty)
    }
    
    // MARK: - Public
    // MARK: - Private
}
