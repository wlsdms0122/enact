//
//  EnactVocabularyTests.swift
//  EnactWarpTests
//
//  Created by JSilver on 10/31/26.
//

@testable import Digit
@testable import EnactWarp
import Foundation
import Testing
import Warp
import WarpSyntax

@Suite("Enact's library over the native verbs")
struct EnactVocabularyTests {
    // MARK: - Property
    private static let anything = "{ closure: { parameters: [ one: Enact.Snapshot ], result: true } }"
    
    // MARK: - Initializer
    // MARK: - Test
    @Test("what ships is what lib/ holds", arguments: [
        ("Enact.yaml", Library.text),
        ("Enact.interface.warpt", Library.types),
        ("Native.interface.warpt", Library.natives)
    ])
    func whatShipsIsWhatTheRepositoryHolds(_ name: String, _ sut: String) throws {
        // Given
        let file = URL(fileURLWithPath: #filePath).resolvingSymlinksInPath()
            .deletingLastPathComponent()   // Vocabulary
            .deletingLastPathComponent()   // EnactTests
            .deletingLastPathComponent()   // Tests
            .deletingLastPathComponent()   // package
            .deletingLastPathComponent()   // the repository
            .appendingPathComponent("lib")
            .appendingPathComponent(name)
        
        // When
        let written = try String(contentsOf: file, encoding: .utf8)
        
        // Then
        #expect(
            sut == written.trimmingCharacters(in: .newlines),
            "lib/\(name) differs from what ships. Run tool/embed-library.sh"
        )
    }
    
    @Test("every native the interface declares is carried out by the Swift of its name, and no Swift stands undeclared")
    func everyDeclaredNativeIsCarriedOut() throws {
        // Given
        let declared = try Loader().interface(try TextEncoding().value(from: Library.natives))
        
        // When
        let sut = (effects: Set(try EnactVocabulary.effects().keys), queries: Set(try EnactVocabulary.queries().keys))
        
        // Then
        #expect(sut.effects.isDisjoint(with: sut.queries))
        #expect(sut.effects.union(sut.queries) == Set(declared.procedures.keys))
    }
    
    @Test("each set of words is the enum the interface declares", arguments: [
        (EnactVocabulary.role.name, EnactVocabulary.role.declaration),
        (EnactVocabulary.direction.name, EnactVocabulary.direction.declaration),
        (EnactVocabulary.button.name, EnactVocabulary.button.declaration),
        (EnactVocabulary.modifier.name, EnactVocabulary.modifier.declaration),
        (EnactVocabulary.pointerButton.name, EnactVocabulary.pointerButton.declaration),
        (EnactVocabulary.biometricOutcome.name, EnactVocabulary.biometricOutcome.declaration),
        (EnactVocabulary.appearance.name, EnactVocabulary.appearance.declaration),
        (EnactVocabulary.contentSize.name, EnactVocabulary.contentSize.declaration),
        (EnactVocabulary.contrast.name, EnactVocabulary.contrast.declaration),
        (EnactVocabulary.orientation.name, EnactVocabulary.orientation.declaration),
        (EnactVocabulary.privacyDecision.name, EnactVocabulary.privacyDecision.declaration),
        (EnactVocabulary.privacyService.name, EnactVocabulary.privacyService.declaration),
        (EnactVocabulary.dataNetwork.name, EnactVocabulary.dataNetwork.declaration),
        (EnactVocabulary.wifiMode.name, EnactVocabulary.wifiMode.declaration),
        (EnactVocabulary.cellularMode.name, EnactVocabulary.cellularMode.declaration),
        (EnactVocabulary.batteryState.name, EnactVocabulary.batteryState.declaration),
        (EnactVocabulary.appState.name, EnactVocabulary.appState.declaration)
    ])
    func eachWordSetIsTheDeclaredEnum(_ name: Warp.Name, _ sut: TypeDeclaration) throws {
        // Given
        let declared = try Loader().interface(try TextEncoding().value(from: Library.types))
        
        // When / Then
        #expect(declared.types[name] == sut, "\(name)")
    }
    
    @Test("each verb of the library is one call of the native of its name, handing its parameters in order, every native has one, and a composition calls none")
    func everyVerbCallsItsNative() throws {
        // Given
        let document = try EnactVocabulary.shipped.get().library
        let library = try Loader().load(document)
        let natives = Set(try EnactVocabulary.natives().procedures.keys.map(\.spelling))
        var verbs: Set<Warp.Name> = []
        
        for (name, sut) in library.procedures {
            // When
            let sent = statements(of: name, in: document).compactMap { statement -> (selector: String, arguments: [Warp.Value])? in
                guard let call = call(in: field("value", of: statement)), natives.contains(call.selector) else { return nil }
                
                return call
            }
            let handed = sent.first?.arguments.map { argument -> Warp.Name? in
                guard case let .string(path)? = field("ref", of: argument) else { return nil }
                
                return Warp.Name(stringLiteral: path)
            }
            
            // Then
            guard !sent.isEmpty else {
                // A composition says it with the verbs, and no native carries its name.
                #expect(!natives.contains(native(of: name)), "\(name)")
                
                continue
            }
            
            verbs.insert(name)
            
            #expect(sent.map(\.selector) == [native(of: name)])
            #expect(handed == sut.signature.parameters.map(\.name), "\(name)")
        }
        
        #expect(Set(verbs.map(native(of:))) == natives)
    }
    
    @Test("each procedure of the library, and the native a verb calls, declares the kinds the specification gives it")
    func eachProcedureDeclaresItsKinds() throws {
        // Given
        let library = try Loader().load(try EnactVocabulary.shipped.get().library)
        let natives = try EnactVocabulary.natives()
        let aimed = [
            "tap", "long_press", "move_slider", "swipe_on", "drag_on", "drag_toward", "pinch", "click", "double_click",
            "right_click", "scroll_by", "perform_action"
        ]
        let judging = ["sleep", "in_area", "nearest"]
        let carrying = ["record", "record_of", "record_log", "repeat", "wait_for", "scroll_to", "wait_for_in", "scroll_to_in"]
        let answering = ["within", "fully_visible", "screen_point", "displayed_text", "wheel_toward"]
        
        for (name, sut) in library.procedures {
            // When
            let verb = String(name.spelling.dropFirst("Enact.".count))
            let expected: Failing = if aimed.contains(verb) {
                .these(["device_refused", "argument_refused", "reference_unfit"])
            } else if judging.contains(verb) {
                .these(["argument_refused"])
            } else if carrying.contains(verb) {
                .anything
            } else if answering.contains(verb) {
                .these([])
            } else {
                .these(["device_refused", "argument_refused"])
            }
            
            // Then
            #expect(sut.signature.failing == expected, "\(name)")
            
            if let called = natives.procedures[Warp.Name(stringLiteral: native(of: name))] {
                #expect(called.signature.failing == expected, "\(native(of: name))")
            }
        }
        
        #expect(Set(aimed + judging + carrying + answering).isSubset(
            of: library.procedures.keys.map { name in String(name.spelling.dropFirst("Enact.".count)) }
        ))
    }
    
    @Test("a scenario that declares less than what it calls is refused by the build")
    func aScenarioDeclaringLessIsRefused() async throws {
        // Given
        let text = scenarioFile("""
        failing: [device_refused, argument_refused]
        body:
          - value: { call: { procedure: tap, arguments: { on: \(snapshotLiteral()) } } }
        """)
        
        // When / Then
        let refusal = await #expect(throws: BuildRefused.self) {
            _ = try await image(of: text)
        }
        
        #expect("\(try #require(refusal))".contains("reference_unfit"), "\(String(describing: refusal))")
    }
    
    @Test("a native reading parameters its declaration does not have is refused")
    func aNativeReadingOtherParametersIsRefused() throws {
        // Given
        let signature = Signature(parameters: [Parameter(name: "on")])
        
        // When / Then
        #expect(throws: ValidationError.self) {
            _ = try Module(procedures: [
                "Enact.Native.tap": Procedure(access: .public, signature: signature, implementation: TapAction())
            ])
        }
    }
    
    @Test("the library builds with the natives and the standard vocabulary")
    func theLibraryBuilds() async throws {
        // Given
        let sut = try EnactVocabulary.shipped.get().linkables
        
        // When / Then
        _ = try await Builder().build(sut)
    }
    
    @Test("running at once is not in what a scenario links")
    func runningAtOnceIsNotLinked() throws {
        // Given
        let sut = try EnactVocabulary.shipped.get().linkables
        
        // When
        let declared = sut.flatMap { module in module.procedures.keys.map(\.spelling) }
        
        // Then
        #expect(declared.contains("Standard.Text.characters"))
        #expect(!declared.contains { name in name.hasPrefix("Standard.Concurrent.") })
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
        let asked = try EnactVocabulary.requests(reachedFrom: entry, in: sut)
        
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
        ("wait_for_in", "{ window: \(windowLiteral), where: \(anything) }", .window),
        ("scroll_to_in", "{ where: \(anything), on: \(snapshotLiteral()), direction: { case: up } }", .window)
    ] as [(String, String?, Surface)])
    func eachVerbAsksOneSurface(_ verb: String, _ arguments: String?, _ expected: Surface) async throws {
        // Given
        let sut = try await image(of: scenarioFile("""
        failing: anything
        body: [ { value: { call: { procedure: \(verb)\(arguments.map { written in ", arguments: \(written)" } ?? "") } } } ]
        """))
        
        // When
        let asked = try EnactVocabulary.requests(reachedFrom: entry, in: sut).keys
            .filter { request in [.describeUI, .describeScreen, .screenshot, .pressKey, .recordVideo].contains(request.operation) }
        
        // Then
        #expect(Set(asked.map(\.surface)) == [expected])
    }
    
    @Test("a run that drives no device asks it for nothing")
    func aRunWithoutDeviceVerbsAsksNothing() async throws {
        // Given
        let sut = try await image(of: verbCall("sleep", "{ sec: 0, because: nothing }"))
        
        // When / Then
        #expect(try EnactVocabulary.requests(reachedFrom: entry, in: sut).isEmpty)
    }
    
    // MARK: - Public
    // MARK: - Private
    private func native(of verb: Warp.Name) -> String {
        verb.spelling.replacingOccurrences(of: "Enact.", with: "Enact.Native.")
    }
    
    private func field(_ key: Warp.Name, of value: Warp.Value?) -> Warp.Value? {
        guard case let .dictionary(fields)? = value else { return nil }
        
        return fields[key]
    }
    
    /// The statements of a procedure's body, as its document writes them.
    private func statements(of procedure: Warp.Name, in document: Warp.Value) -> [Warp.Value] {
        let declared = field(Warp.Name(stringLiteral: procedure.spelling), of: field("procedures", of: document))
        
        guard case let .array(statements)? = field("body", of: declared) else { return [] }
        
        return statements
    }
    
    /// The call a statement's value makes, itself or as what it returns.
    private func call(in value: Warp.Value?) -> (selector: String, arguments: [Warp.Value])? {
        let call = field("call", of: value) ?? field("call", of: field("return", of: value))
        
        guard case let .string(selector)? = field("procedure", of: call) else { return nil }
        guard case let .array(arguments)? = field("arguments", of: call) else { return (selector, []) }
        
        return (selector, arguments)
    }
}
