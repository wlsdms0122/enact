//
//  EngineTests.swift
//  EnactTests
//
//  Created by JSilver on 10/31/26.
//

@testable import Digit
@testable import Enact
@testable import EnactWarp
import Foundation
import Testing
import Warp

@Suite("An engine reads a scenario and every one it calls, and builds them")
struct EngineTests {
    // MARK: - Property
    private let directory: URL
    private let sut: Engine
    
    // MARK: - Initializer
    init() throws {
        directory = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
            .appendingPathComponent("enact-scenarios-\(UUID().uuidString)", isDirectory: true)
        sut = try Engine()
        
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try write("login", """
        name: Login
        uses: [Enact]
        procedures:
          main:
            access: public
            parameters:
              - user: String
            failing: anything
            body:
              - let: name
                value: { call: { procedure: type_text, arguments: { text: { ref: user } } } }
        """)
        try write("checkout", """
        name: Checkout
        uses: [Enact, Login]
        procedures:
          main:
            access: public
            parameters:
              - amount: Int
              - note: { type: String?, hint: "what the transfer says" }
              - way: Enact.Direction?
            failing: anything
            body:
              - let: signIn
                value: { call: { procedure: Login.main, arguments: { user: me } } }
              - let: shot
                value: { call: { procedure: screenshot } }
        """)
        try write("broken", "procedures: [")
    }
    
    // MARK: - Test
    @Test("a scenario is built with every scenario it calls, and the graph says who calls whom and what each asks of a device")
    func aScenarioIsBuiltWithWhatItCalls() async throws {
        defer { cleanUp() }
        
        // Given
        // When
        let scenario = try await sut.check(.named("Checkout"), store: SearchPathStore(roots: [directory]))
        
        // Then
        #expect(scenario.scenarios == ["Checkout", "Login"])
        #expect(scenario.graph == [
            Scenario.Calls(scenario: "Checkout", calls: ["Login"], verbs: ["screenshot", "type_text"]),
            Scenario.Calls(scenario: "Login", calls: [], verbs: ["type_text"])
        ])
    }
    
    @Test("an input is read as the type its parameter declares, and an optional one may be left out")
    func anInputIsReadAsItsType() async throws {
        defer { cleanUp() }
        
        // Given
        let scenario = try await sut.check(.named("Checkout"), store: SearchPathStore(roots: [directory]))
        
        // When
        let arguments = try #require(scenario.entry).arguments(from: ["amount": "1000"])
        
        // Then
        #expect(arguments == ["amount": .int(1000), "note": .null, "way": .null])
    }
    
    @Test("an input naming a case is that case of the enum its parameter declares")
    func anInputNamesACase() async throws {
        defer { cleanUp() }
        
        // Given
        let scenario = try await sut.check(.named("Checkout"), store: SearchPathStore(roots: [directory]))
        
        // When
        let arguments = try #require(scenario.entry).arguments(from: ["amount": "1", "way": "up"])
        
        // Then
        #expect(arguments["way"] == (try Warp.Value.holding([], named: "Enact.Direction.up")))
    }
    
    @Test("a run with an optional input left out goes to its end")
    func aRunWithAnOptionalLeftOutCompletes() async throws {
        defer { cleanUp() }
        
        // Given
        let scenario = try await sut.check(.named("Checkout"), store: SearchPathStore(roots: [directory]))
        let entry = try #require(scenario.entry)
        let stage = try DeviceStage()
        let vocabulary = try EnactVocabulary.shipped.get()
        
        // When
        let report = await ScenarioRunner(vocabulary: vocabulary).run(
            scenario.image,
            entry: entry.name,
            arguments: try entry.arguments(from: ["amount": "1000"]),
            scenario: scenario.name,
            statements: entry.statements,
            device: stage.environment.device,
            lock: DeviceLock(directory: stage.directory.appendingPathComponent("run-lock")),
            outputDirectory: stage.environment.outputDirectory
        )
        
        // Then
        #expect(report.outcome == .completed, "\(report.detail ?? "")")
        #expect(entry.statements.contains(StatementAddress(["signIn", "name"])))
    }
    
    @Test("an input the entry does not take, one it needs and lacks, and one that does not spell its type are refused", arguments: [
        ["amount": "1", "amout": "2"],
        [:],
        ["amount": "a lot"],
        ["amount": "1", "way": "north"]
    ])
    func aWrongInputIsRefused(_ inputs: [String: String]) async throws {
        defer { cleanUp() }
        
        // Given
        let entry = try #require(try await sut.check(.named("Checkout"), store: SearchPathStore(roots: [directory])).entry)
        
        // When / Then
        #expect(throws: InputRefused.self) { try entry.arguments(from: inputs) }
    }
    
    @Test("a scenario with no public main builds, with no entry")
    func aScenarioWithoutMainBuilds() async throws {
        defer { cleanUp() }
        
        // Given
        try write("helper", """
        name: Helper
        uses: [Enact]
        procedures:
          tidy:
            access: public
            body: [ { let: x, value: 1 } ]
        """)
        
        // When
        let scenario = try await sut.check(.named("Helper"), store: SearchPathStore(roots: [directory]))
        
        // Then
        #expect(scenario.entry == nil)
    }
    
    @Test("a scenario with no public main is type-checked")
    func aScenarioWithoutMainIsTypeChecked() async throws {
        defer { cleanUp() }
        
        // Given
        try write("helper", """
        name: Helper
        uses: [Enact]
        procedures:
          tidy:
            access: public
            body: [ { let: x, type: Int, value: "one" } ]
        """)
        
        // When / Then
        await #expect(throws: ScenarioRefused.self) {
            _ = try await sut.check(.named("Helper"), store: SearchPathStore(roots: [directory]))
        }
    }
    
    @Test("a run of a scenario with no public main is refused")
    func aRunWithoutMainIsRefused() async throws {
        defer { cleanUp() }
        
        // Given
        try write("helper", """
        name: Helper
        uses: [Enact]
        procedures:
          tidy:
            access: public
            body: [ { let: x, value: 1 } ]
        """)
        
        // When
        let report = await sut.run(
            .named("Helper"),
            store: SearchPathStore(roots: [directory]),
            udid: "none",
            outputDirectory: directory.appendingPathComponent("out")
        )
        
        // Then
        #expect(report.refused == .loadFailed)
        #expect(report.detail?.contains("no public procedure called main") == true)
    }
    
    @Test("a call reaches the scenario that declares the name, whatever its file is called")
    func aCallReachesTheDeclaredName() async throws {
        defer { cleanUp() }
        
        // Given
        try write("sign-in-flow", """
        name: SignIn
        uses: [Enact]
        procedures:
          main:
            access: public
            body: [ { let: x, value: 1 } ]
        """)
        try write("caller", """
        name: Caller
        uses: [Enact, SignIn]
        procedures:
          main:
            access: public
            body: [ { let: signIn, value: { call: { procedure: SignIn.main } } } ]
        """)
        
        // When
        let scenario = try await sut.check(.named("Caller"), store: SearchPathStore(roots: [directory]))
        
        // Then
        #expect(scenario.scenarios == ["Caller", "SignIn"])
        #expect(scenario.graph.first { calls in calls.scenario == "Caller" }?.calls == ["SignIn"])
    }
    
    @Test("a scenario in a folder at any depth is found under the name it declares, and a hidden folder is passed over")
    func aScenarioInAFolderIsFound() async throws {
        defer { cleanUp() }
        
        // Given
        try write("flows/pay/transfer", """
        name: Transfer
        uses: [Enact, Login]
        procedures:
          main:
            access: public
            failing: anything
            body: [ { let: signIn, value: { call: { procedure: Login.main, arguments: { user: me } } } } ]
        """)
        try write(".draft/login", "name: Login\nprocedures: { main: 3 }")
        
        // When
        let scenario = try await sut.check(.named("Transfer"), store: SearchPathStore(roots: [directory]))
        
        // Then
        #expect(scenario.scenarios == ["Login", "Transfer"])
    }
    
    @Test("a scenario is not found under its file's name")
    func aFileNameIsNoName() async throws {
        defer { cleanUp() }
        
        // Given
        // When
        let refusal = await #expect(throws: ScenarioLookupError.self) {
            _ = try await sut.check(.named("checkout"), store: SearchPathStore(roots: [directory]))
        }
        
        // Then
        #expect("\(try #require(refusal))".hasPrefix("no scenario declares the name 'checkout'"))
    }
    
    @Test("a root that is no directory is refused, not passed over")
    func aMissingRootIsRefused() async throws {
        defer { cleanUp() }
        
        // Given
        let missing = directory.appendingPathComponent("nowhere")
        
        // When
        let refusal = await #expect(throws: ScenarioLookupError.self) {
            _ = try await sut.check(.named("Checkout"), store: SearchPathStore(roots: [directory, missing]))
        }
        
        // Then
        #expect("\(try #require(refusal))" == "no directory to find scenarios in at \(missing.path)")
    }
    
    @Test("a file reached from two roots, or handed and found as well, is one scenario")
    func aFileReachedTwiceIsOne() async throws {
        defer { cleanUp() }
        
        // Given
        try write("flows/pay", """
        name: Pay
        uses: [Enact, Login]
        procedures:
          main:
            access: public
            failing: anything
            body: [ { let: signIn, value: { call: { procedure: Login.main, arguments: { user: me } } } } ]
        """)
        let roots = [directory, directory.appendingPathComponent("flows")]
        
        // When
        let searched = try await sut.check(.named("Pay"), store: SearchPathStore(roots: roots))
        let run = try await sut.check(.source(ScenarioSource(reading: file("checkout"))), store: SearchPathStore(roots: roots))
        
        // Then
        #expect(searched.scenarios == ["Login", "Pay"])
        #expect(run.scenarios == ["Checkout", "Login"])
    }
    
    @Test("a run of a text that declares no name is called by its file's")
    func aRunOfANamelessTextIsCalledByItsFile() async throws {
        defer { cleanUp() }
        
        // Given
        let source = ScenarioSource(
            file: "walk.yaml",
            text: "uses: [Enact]\nprocedures:\n  main:\n    access: public\n    body: [ { let: x, value: 1 } ]"
        )
        
        // When
        let scenario = try await sut.check(.source(source), store: SearchPathStore(roots: [directory]))
        
        // Then
        #expect(scenario.name == "walk")
        #expect(scenario.entry != nil)
    }
    
    @Test("a text that declares no name is no module, so it runs beside the scenario that declares its file's name and may reach it")
    func aNamelessTextIsNoModule() async throws {
        defer { cleanUp() }
        
        // Given
        try write("home", """
        name: Home
        uses: [Enact, Login]
        procedures:
          main:
            access: public
            failing: anything
            body: [ { let: signIn, value: { call: { procedure: Login.main, arguments: { user: me } } } } ]
        """)
        let source = ScenarioSource(
            file: "Login.yaml",
            text: """
            uses: [Enact, Home]
            procedures:
              main:
                access: public
                failing: anything
                body: [ { let: home, value: { call: { procedure: Home.main } } } ]
            """
        )
        
        // When
        let scenario = try await sut.check(.source(source), store: SearchPathStore(roots: [directory]))
        
        // Then
        #expect(scenario.name == "Login")
        #expect(scenario.graph == [
            Scenario.Calls(scenario: "Home", calls: ["Login"], verbs: ["type_text"]),
            Scenario.Calls(scenario: "Login", calls: ["Home"], verbs: ["type_text"]),
            Scenario.Calls(scenario: "Login", calls: [], verbs: ["type_text"])
        ])
        #expect(try #require(scenario.entry).statements.contains(StatementAddress(["home", "signIn", "name"])))
    }
    
    @Test("a text declaring a module of the vocabulary is refused in its own file where it is run, handed or named", arguments: [
        "Enact", "Native", "Standard"
    ])
    func aVocabularyNameIsRefusedWhereRun(_ name: String) async throws {
        defer { cleanUp() }
        
        // Given
        let text = "name: \(name)\nuses: [Enact]\nprocedures:\n  main:\n    access: public\n    body: [ { let: x, value: 1 } ]"
        
        try write("impostor", text)
        
        for root in [ScenarioRoot.source(ScenarioSource(file: file("impostor"), text: text)), .named(name)] {
            // When
            let refusal = await #expect(throws: ScenarioRefused.self) {
                _ = try await sut.check(root, store: SearchPathStore(roots: [directory]))
            }
            
            // Then
            #expect(refusal?.description == "\(file("impostor")): '\(name)' is a module of the vocabulary, and a scenario declares another name")
        }
    }
    
    @Test("a scenario declaring a module of the vocabulary is no module a call reaches", arguments: ["Enact", "Standard"])
    func aVocabularyNameIsNoScenario(_ name: String) async throws {
        defer { cleanUp() }
        
        // Given
        try write("impostor", "name: \(name)\nprocedures: { main: 3 }")
        
        // When
        let scenario = try await sut.check(.named("Checkout"), store: SearchPathStore(roots: [directory]))
        
        // Then
        #expect(scenario.scenarios == ["Checkout", "Login"])
    }
    
    @Test("a name two scenarios declare is refused where a scenario uses it, and nowhere else")
    func aNameDeclaredTwiceIsRefusedWhereCalled() async throws {
        defer { cleanUp() }
        
        // Given
        for file in ["twin-a", "twin-b"] {
            try write(file, """
            name: Twin
            uses: [Enact]
            procedures:
              main:
                access: public
                body: [ { let: x, value: 1 } ]
            """)
        }
        try write("caller", """
        name: Caller
        uses: [Enact, Twin]
        procedures:
          main:
            access: public
            body: [ { let: twin, value: { call: { procedure: Twin.main } } } ]
        """)
        
        // When
        let refusal = await #expect(throws: ScenarioLookupError.self) {
            _ = try await sut.check(.named("Caller"), store: SearchPathStore(roots: [directory]))
        }
        
        // Then
        #expect("\(try #require(refusal))".hasSuffix("\(file("twin-a")), \(file("twin-b"))"))
        _ = try await sut.check(.named("Checkout"), store: SearchPathStore(roots: [directory]))
    }
    
    @Test("two scenarios declaring one type stop no scenario that uses only one of them, or neither", arguments: ["Checkout", "Shop"])
    func aScenarioIsReadBesideWhatItUses(_ name: String) async throws {
        defer { cleanUp() }
        
        // Given
        try write("sign-in", Self.signIn)
        try write("pay", """
        name: Pay
        uses: [Enact]
        types:
          Account: { struct: { number: String } }
        procedures:
          main:
            access: public
            body: [ { let: x, value: 1 } ]
        """)
        try write("shop", """
        name: Shop
        uses: [SignIn]
        procedures:
          greet:
            access: public
            parameters: [ who: Account ]
            body: [ { let: x, value: 1 } ]
        """)
        
        // When / Then
        _ = try await sut.check(.named(name), store: SearchPathStore(roots: [directory]))
    }
    
    @Test("a scenario used for its types alone is built, and is not among those called")
    func aUsedScenarioIsBuiltWithoutACall() async throws {
        defer { cleanUp() }
        
        // Given
        try write("sign-in", Self.signIn)
        try write("greeter", """
        name: Greeter
        uses: [Enact, SignIn]
        procedures:
          main:
            access: public
            parameters: [ who: "SignIn.Account?" ]
            body: [ { let: x, value: 1 } ]
        """)
        
        // When
        let scenario = try await sut.check(.named("Greeter"), store: SearchPathStore(roots: [directory]))
        
        // Then
        #expect(scenario.scenarios == ["Greeter", "SignIn"])
        #expect(scenario.graph.map(\.calls) == [[], []])
    }
    
    @Test("a used name no text declares is refused where it is written, however far from the scenario run, with the texts that do not read")
    func aUsedNameNotFoundIsRefusedWhereItIsWritten() async throws {
        defer { cleanUp() }
        
        // Given
        try write("shop", """
        name: Shop
        uses: [Enact, Logn]
        procedures:
          main:
            access: public
            body: [ { let: x, value: 1 } ]
        """)
        try write("caller", """
        name: Caller
        uses: [Enact, Shop]
        procedures:
          main:
            access: public
            body: [ { let: shop, value: { call: { procedure: Shop.main } } } ]
        """)
        
        // When
        let refusal = await #expect(throws: ScenarioRefused.self) {
            _ = try await sut.check(.named("Caller"), store: SearchPathStore(roots: [directory]))
        }
        
        // Then
        let said = "\(try #require(refusal))"
        
        #expect(said.hasPrefix("\(file("shop")):2:15: no module 'Logn'"), "\(said)")
        #expect(said.contains("\n\(file("broken")):"), "\(said)")
    }
    
    @Test("a name no text declares is refused with the texts that do not read, run or used", arguments: [
        ("Lost", "no scenario declares the name 'Lost'"),
        ("Caller", "caller.yaml:2:15: no module 'Lost'")
    ])
    func aNameNotFoundNamesTheTextsThatDoNotRead(_ name: String, _ refused: String) async throws {
        defer { cleanUp() }
        
        // Given
        try write("lost", "name: Lost\nprocedures: [")
        try write("caller", """
        name: Caller
        uses: [Enact, Lost]
        procedures:
          main:
            access: public
            body: [ { let: lost, value: { call: { procedure: Lost.main } } } ]
        """)
        
        // When
        let refusal = await #expect(throws: (any Error).self) {
            _ = try await sut.check(.named(name), store: SearchPathStore(roots: [directory]))
        }
        
        // Then
        let said = "\(try #require(refusal))"
        
        #expect(said.contains(refused), "\(said)")
        #expect(said.contains("\(file("lost")):3:1:"), "\(said)")
    }
    
    @Test("a name no text declares is refused with the files that are not UTF-8, and a folder named as a scenario is none of them", arguments: [
        ("Lost", "no scenario declares the name 'Lost'"),
        ("Caller", "caller.yaml:2:15: no module 'Lost'")
    ])
    func aNameNotFoundNamesTheFilesThatGiveNoText(_ name: String, _ refused: String) async throws {
        defer { cleanUp() }
        
        // Given
        try Data("name: Lost # caf\u{E9}".unicodeScalars.map { scalar in UInt8(scalar.value) }).write(to: URL(fileURLWithPath: file("latin")))
        try write("folder.yaml/inside", "name: Inside")
        try write("caller", """
        name: Caller
        uses: [Enact, Lost]
        procedures:
          main:
            access: public
            body: [ { let: lost, value: { call: { procedure: Lost.main } } } ]
        """)
        
        // When
        let refusal = await #expect(throws: (any Error).self) {
            _ = try await sut.check(.named(name), store: SearchPathStore(roots: [directory]))
        }
        
        // Then
        let said = "\(try #require(refusal))"
        
        #expect(said.contains(refused), "\(said)")
        #expect(said.contains("\(file("latin")): "), "\(said)")
        #expect(!said.contains("\(file("folder")): "), "\(said)")
    }
    
    @Test("a file that is not UTF-8 stops no scenario that does not need it")
    func aFileThatGivesNoTextStopsNoOther() async throws {
        defer { cleanUp() }
        
        // Given
        try Data([0x6E, 0xE9]).write(to: URL(fileURLWithPath: file("latin")))
        
        // When / Then
        _ = try await sut.check(.named("Checkout"), store: SearchPathStore(roots: [directory]))
    }
    
    @Test("a scenario named without being used is refused with what to write under uses, in a call as in a type, and one the search does not find is not", arguments: [
        ("body: [ { let: signIn, value: { call: { procedure: Login.main, arguments: { user: me } } } } ]", "Login"),
        ("body:\n      - { let: one, value: { closure: { result: { Login.main: { user: me } } } } }", "Login"),
        ("parameters: [ who: \"Array<SignIn.Account>\" ]\n    body: [ { let: x, value: 1 } ]", "SignIn"),
        ("body: [ { let: gone, value: { call: { procedure: Gone.main } } } ]", nil)
    ] as [(String, String?)])
    func aScenarioNamedWithoutUsesIsPointedAt(_ written: String, _ missing: String?) async throws {
        defer { cleanUp() }
        
        // Given
        try write("sign-in", Self.signIn)
        try write("caller", "name: Caller\nuses: [Enact]\nprocedures:\n  main:\n    access: public\n    failing: anything\n    \(written)\n")
        
        // When
        let refusal = await #expect(throws: ScenarioRefused.self) {
            _ = try await sut.check(.named("Caller"), store: SearchPathStore(roots: [directory]))
        }
        
        // Then
        let said = "\(try #require(refusal))"
        
        #expect(said.hasPrefix("\(file("caller")):"), "\(said)")
        
        guard let missing else {
            #expect(!said.contains("under uses"), "\(said)")
            
            return
        }
        
        #expect(said.hasSuffix("The search finds a scenario named \(missing): write \(missing) under uses"), "\(said)")
    }
    
    @Test("a used scenario whose declarations do not read is refused in its own text")
    func aUsedScenarioIsRefusedInItsOwnText() async throws {
        defer { cleanUp() }
        
        // Given
        try write("mapped", """
        name: Mapped
        uses: [Enact]
        procedures:
          main:
            access: public
            parameters: { user: String }
            body: [ { let: x, value: 1 } ]
        """)
        try write("caller", """
        name: Caller
        uses: [Enact, Mapped]
        procedures:
          main:
            access: public
            body: [ { let: mapped, value: { call: { procedure: Mapped.main, arguments: { user: me } } } } ]
        """)
        
        // When
        let refusal = await #expect(throws: ScenarioRefused.self) {
            _ = try await sut.check(.named("Caller"), store: SearchPathStore(roots: [directory]))
        }
        
        // Then
        let said = "\(try #require(refusal))"
        
        #expect(said.hasPrefix("\(file("mapped")):6:"), "\(said)")
    }
    
    @Test("two scenarios that use each other are refused as such")
    func aCycleIsRefusedAsOne() async throws {
        defer { cleanUp() }
        
        // Given
        for (name, other) in [("One", "Two"), ("Two", "One")] {
            try write(name, """
            name: \(name)
            uses: [Enact, \(other)]
            procedures:
              main:
                access: public
                body: [ { let: called, value: { call: { procedure: \(other).main } } } ]
            """)
        }
        
        // When
        let refusal = await #expect(throws: ScenarioRefused.self) {
            _ = try await sut.check(.named("One"), store: SearchPathStore(roots: [directory]))
        }
        
        // Then
        let said = "\(try #require(refusal))"
        
        #expect(said.contains("need each other"), "\(said)")
    }
    
    @Test("a name YAML once read as a flag is a name, where it is declared and where it is used")
    func aNameThatWasAFlagIsAName() async throws {
        defer { cleanUp() }
        
        // Given
        try write("off", """
        name: Off
        uses: [Enact]
        procedures:
          main:
            access: public
            body: [ { let: x, value: 1 } ]
        """)
        try write("caller", """
        name: Caller
        uses: [Enact, Off]
        procedures:
          main:
            access: public
            body: [ { let: off, value: { call: { procedure: Off.main } } } ]
        """)
        
        // When
        let scenario = try await sut.check(.named("Caller"), store: SearchPathStore(roots: [directory]))
        
        // Then
        #expect(scenario.scenarios == ["Caller", "Off"])
    }
    
    @Test("a folder under a root reached by a link is not searched, and a file reached by one is, as a root is")
    func aLinkedFolderIsNotSearched() async throws {
        defer { cleanUp() }
        
        // Given
        let root = directory.appendingPathComponent("flows")
        let rootLink = directory.appendingPathComponent("root-link")
        
        try write("common/sign-in", Self.signIn)
        try write("single", "name: Single")
        try write("flows/inside", "name: Inside")
        try FileManager.default.createSymbolicLink(
            at: root.appendingPathComponent("shared"),
            withDestinationURL: directory.appendingPathComponent("common")
        )
        try FileManager.default.createSymbolicLink(
            at: root.appendingPathComponent("linked.yaml"),
            withDestinationURL: URL(fileURLWithPath: file("single"))
        )
        try FileManager.default.createSymbolicLink(at: rootLink, withDestinationURL: root)
        
        // When
        let sources = try SearchPathStore(roots: [root]).sources()
        let linked = try SearchPathStore(roots: [rootLink]).sources()
        
        // Then
        #expect(sources.map(\.name) == ["Inside", "Single"])
        #expect(linked.map(\.name) == ["Inside", "Single"])
    }
    
    @Test("a build refusal names the file it stands in, at the line and column of its text")
    func aBuildRefusalIsPlacedInTheText() async throws {
        defer { cleanUp() }
        
        // Given
        try write("typo", """
        name: Typo
        uses: [Enact]
        procedures:
          main:
            access: public
            failing: anything
            body:
              - let: typed
                value: { call: { procedure: type_text, arguments: { text: 3 } } }
        """)
        try write("caller", """
        name: Caller
        uses: [Enact, Typo]
        procedures:
          main:
            access: public
            body: [ { let: typo, value: { call: { procedure: Typo.main } } } ]
        """)
        
        // When
        let refusal = await #expect(throws: ScenarioRefused.self) {
            _ = try await sut.check(.named("Caller"), store: SearchPathStore(roots: [directory]))
        }
        
        // Then
        #expect("\(try #require(refusal))" == "\(file("typo")):9:61: sending 'Enact.type_text' with text, which holds Int where String is declared")
    }
    
    @Test("a text the front end refuses is named with the line and column of the refusal")
    func aFrontEndRefusalNamesTheScenario() async throws {
        defer { cleanUp() }
        
        // Given
        try write("unknown", """
        name: Unknown
        uses: [Enact]
        procedures:
          main:
            access: public
            body: [ { let: x, value: { call: { procedure: fly } } } ]
        """)
        
        // When
        let refusal = await #expect(throws: ScenarioRefused.self) {
            _ = try await sut.check(.named("Unknown"), store: SearchPathStore(roots: [directory]))
        }
        
        // Then
        #expect("\(try #require(refusal))".hasPrefix("\(file("unknown")):6:"))
    }
    
    @Test("a run refused before the device says why, and is written when asked")
    func aRefusedRunIsReported() async throws {
        defer { cleanUp() }
        
        // Given
        // When
        let report = await sut.run(
            .named("Checkout"),
            store: SearchPathStore(roots: [directory]),
            udid: "booted",
            inputs: ["amout": "1"],
            outputDirectory: directory.appendingPathComponent("out"),
            record: true
        )
        
        // Then
        #expect(report.refused == .inputsRejected)
        #expect(report.reportPath.map { path in FileManager.default.fileExists(atPath: path) } == true)
    }
    
    @Test("a query of a screen answers of a look written down, with no device", arguments: [("Home", "true"), ("Settings", "false")])
    func aQueryAnswersOfALookWrittenDown(_ heading: String, _ answer: String) async throws {
        defer { cleanUp() }
        
        // Given
        try write("home", Self.home)
        
        let look = Look(
            screen: try Screen(width: 400, height: 800),
            tree: [Element(label: heading, role: .heading, frame: Element.Frame(x: 0, y: 0, width: 400, height: 40))]
        )
        let query = try await sut.query("Home.shown", store: SearchPathStore(roots: [directory]))
        
        // When
        let answered = try await sut.answer(query, of: try JSONEncoder().encode(look))
        
        // Then
        #expect(answered == answer)
    }
    
    @Test("a name that is no query of a screen is refused", arguments: [
        ("Home.act", "is no query of a screen"),
        ("Home.helper", "declares no public procedure"),
        ("Home.absent", "declares no public procedure"),
        ("shown", "names no module")
    ])
    func aNameThatIsNoQueryIsRefused(_ name: String, _ said: String) async throws {
        defer { cleanUp() }
        
        // Given
        try write("home", Self.home)
        
        // When
        let refusal = await #expect(throws: QueryRefused.self) {
            _ = try await sut.query(name, store: SearchPathStore(roots: [directory]))
        }
        
        // Then
        #expect(try #require(refusal).description.contains(said), "\(String(describing: refusal))")
    }
    
    // MARK: - Public
    // MARK: - Private
    private static let signIn = """
        name: SignIn
        uses: [Enact]
        types:
          Account: { struct: { user: String } }
        procedures:
          main:
            access: public
            body: [ { let: x, value: 1 } ]
        """
    
    private static let home = """
        name: Home
        uses: [Enact]
        procedures:
          shown:
            access: public
            const: true
            isolated: true
            parameters: [ screen: Enact.Screen ]
            returns: Bool
            result: { of: { count: { of: { ref: screen.elements }, filter: { closure: { parameters: [ one: Enact.Snapshot ], result: { of: { ref: one.label }, is: Home } } } } }, greater_than: 0 }
          helper:
            const: true
            isolated: true
            parameters: [ screen: Enact.Screen ]
            returns: Bool
            result: true
          act:
            access: public
            failing: anything
            body:
              - let: seen
                value: { call: { procedure: look } }
        """
    
    private func write(_ name: String, _ text: String) throws {
        let file = directory.appendingPathComponent("\(name).yaml")
        
        try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try text.write(to: file, atomically: true, encoding: .utf8)
    }
    
    private func file(_ name: String) -> String {
        directory.appendingPathComponent("\(name).yaml").path
    }
    
    private func cleanUp() {
        try? FileManager.default.removeItem(at: directory)
    }
}
