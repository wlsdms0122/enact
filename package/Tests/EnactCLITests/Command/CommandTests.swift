//
//  CommandTests.swift
//  EnactCLITests
//
//  Created by JSilver on 12/24/26.
//

@testable import Digit
@testable import EnactCLI
@testable import EnactWarp
import Foundation
import Testing

@Suite("A command says how it ended by its status, and what it found on standard output")
struct CommandTests {
    // MARK: - Property
    private static let latin = Data([0x6E, 0x61, 0x6D, 0x65, 0x3A, 0x20, 0xE9])
    
    /// Starts a command as a script does one it leaves in the background.
    private static let ignoringInterrupts = ["/bin/sh", "-c", #"trap "" INT; exec "$@""#, "sh"]
    
    private let directory: URL
    private let sut = EnactCommand()
    
    // MARK: - Initializer
    init() throws {
        directory = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
            .appendingPathComponent("enact-command-\(UUID().uuidString)", isDirectory: true)
        
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try Self.latin.write(to: directory.appendingPathComponent("latin.yaml"))
    }
    
    // MARK: - Test
    @Test("a scenario that is there and is not UTF-8 is a run refused as load_failed, from a file and from standard input", arguments: ["latin.yaml", "-"])
    func aTextThatDoesNotReadIsReported(_ scenario: String) throws {
        defer { cleanUp() }
        
        // Given
        let named = scenario == "-" ? scenario : directory.appendingPathComponent(scenario).path
        
        // When
        let ended = try sut.run(["run", named, "--udid", "booted", "--json"], input: Self.latin)
        
        // Then
        let report = try #require(try JSONSerialization.jsonObject(with: Data(ended.output.utf8)) as? [String: Any])
        
        #expect(ended.status == 1)
        #expect(report["refused"] as? String == "load_failed")
        #expect((report["detail"] as? String)?.hasPrefix("\(named): ") == true)
    }
    
    @Test(
        "a signal ends a command still reading from standard input, whichever device it is for",
        arguments: [
            ([], [SIGINT]),
            ([], [SIGTERM]),
            ([], [SIGHUP]),
            (Self.ignoringInterrupts, [SIGINT]),
            (["/usr/bin/nohup"], [SIGHUP, SIGINT])
        ] as [([String], [Int32])],
        [
            ["run", "-", "--udid", "booted"],
            ["run", "-", "--udid", "mac"],
            ["device", "set-pasteboard", "--udid", "booted", "-"]
        ]
    )
    func aSignalEndsTheReading(_ start: ([String], [Int32]), _ command: [String]) async throws {
        defer { cleanUp() }
        
        // Given
        let (starter, signals) = start
        
        // When
        let ended = try await sut.run(command, startedBy: starter, signalled: signals, within: 10)
        
        // Then
        #expect(ended?.count == signals.count)
        #expect(ended?.reason == .uncaughtSignal)
    }
    
    /// Nobody reads the answers, so the line in hand does not end. No line is one of a command.
    @Test("a second signal ends a session that the first does not, and a hangup sent again is no second", arguments: [
        ([], [SIGINT, SIGINT]),
        ([], [SIGTERM, SIGTERM]),
        ([], [SIGHUP, SIGHUP, SIGTERM]),
        (Self.ignoringInterrupts, [SIGINT, SIGINT]),
        (Self.ignoringInterrupts, [SIGINT, SIGTERM]),
        (Self.ignoringInterrupts, [SIGTERM, SIGINT])
    ] as [([String], [Int32])])
    func aSecondSignalEndsASession(_ starter: [String], _ signals: [Int32]) async throws {
        defer { cleanUp() }
        
        // Given
        let lines = Data(String(repeating: "nonsense\n", count: 5_000).utf8)
        
        // When
        let ended = try await sut.run(
            ["device", "session", "--udid", "mac"],
            startedBy: starter,
            input: lines,
            signalled: signals,
            within: 10
        )
        
        // Then
        #expect(ended?.count == signals.count)
        #expect(ended?.reason == .uncaughtSignal)
    }
    
    @Test("a hangup ends a session as an interrupt does, but for one started to outlive its terminal", arguments: [
        ([], [SIGINT], 1),
        ([], [SIGHUP, SIGINT], 1),
        (["/usr/bin/nohup"], [SIGHUP, SIGINT], 2)
    ] as [([String], [Int32], Int)])
    func aHangupEndsASession(_ starter: [String], _ signals: [Int32], _ count: Int) async throws {
        defer { cleanUp() }
        
        // Given
        // When
        let ended = try await sut.run(
            ["device", "session", "--udid", "mac"],
            startedBy: starter,
            input: Data("nonsense\n".utf8),
            signalled: signals,
            within: 10
        )
        
        // Then
        #expect(ended?.count == count)
        #expect(ended?.reason == .exit)
    }
    
    @Test("a record that cannot be written is told in the report, and the stream stays one JSON object a line")
    func aLostRecordIsToldInTheReport() throws {
        defer { cleanUp() }
        
        // Given
        let file = directory.appendingPathComponent("latin.yaml").path
        
        // When
        let ended = try sut.run(["run", "Gone", "--udid", "booted", "--path", directory.path, "--json", "--stream", "--report", "--out-dir", file])
        
        // Then
        let report = try #require(try JSONSerialization.jsonObject(with: Data(ended.output.utf8)) as? [String: Any])
        let events = ended.error.split(separator: "\n").map { line in try? JSONSerialization.jsonObject(with: Data(line.utf8)) }
        
        #expect(ended.status == 1)
        #expect((report["lostReport"] as? String)?.isEmpty == false)
        #expect(report["refused"] as? String == "load_failed")
        #expect(events.count == 1)
        #expect(events.allSatisfy { event in event != nil }, "\(ended.error)")
    }
    
    @Test("each command ends 0 where it did what it was asked, 1 where it did not, and 64 where the command line does not read", arguments: [
        (["check", "Home", "--path", "."], 0, "Home  ok"),
        (["check", "home.yaml"], 0, "Home  ok"),
        (["check", "latin.yaml"], 1, "latin.yaml: "),
        (["check", "Gone", "--path", "."], 1, "no scenario declares the name 'Gone'"),
        (["graph", "Home", "--path", "."], 0, "Home"),
        (["graph", "Home", "--path", ".", "--json"], 0, "[\n  {\n    \"calls\" : ["),
        (["graph", "Gone", "--path", "."], 1, "no scenario declares the name 'Gone'"),
        (["eval", "Home.shown", "--path", ".", "--look", "look.json"], 0, "true"),
        (["eval", "Home.main", "--path", ".", "--look", "look.json"], 1, "Home.main"),
        (["run", "Home", "--udid", "booted", "--path", ".", "--input", "who=me"], 1, "Home  booted  refused"),
        (["run", "Gone", "--udid", "booted", "--path", "."], 1, "Gone  booted  refused"),
        (["run", "gone.yaml", "--udid", "booted"], 64, ""),
        (["check", "gone.yaml"], 64, ""),
        (["run", "Home", "--udid", "booted"], 64, ""),
        (["run", "home.yaml", "--udid", "booted", "--input", "who"], 64, ""),
        (["run", "home.yaml", "--udid", "booted", "--input", "who=me", "--input", "who=you"], 64, ""),
        (["run", "home.yaml", "--udid", "booted", "--stop-at", "a", "--stop-before", "b"], 64, ""),
        (["run", "home.yaml", "--udid", "booted", "--quietly"], 64, ""),
        (["run", "home.yaml"], 64, ""),
        (["library"], 0, "tap(on: Enact.Snapshot, at: Enact.Point?)\n"),
        (["library", "tap"], 0, "tap(on: Enact.Snapshot, at: Enact.Point?)\n  Taps a snapshot"),
        (["library", "Enact.Direction"], 0, "Enact.Direction: down, left, right, up\n"),
        (["library", "tapp"], 64, ""),
        (["eval", "Home.shown", "--look", "look.json"], 64, ""),
        (["eval", "Home.shown", "--path", ".", "--look", "gone.json"], 64, "")
    ] as [([String], Int32, String)])
    func aCommandEndsWithItsStatus(_ arguments: [String], _ status: Int32, _ output: String) throws {
        defer { cleanUp() }
        
        // Given
        try Self.home.write(to: directory.appendingPathComponent("home.yaml"), atomically: true, encoding: .utf8)
        try JSONEncoder()
            .encode(Look(
                screen: try Screen(width: 400, height: 800),
                tree: [Element(label: "Home", role: .heading, frame: Element.Frame(x: 0, y: 0, width: 400, height: 40))]
            ))
            .write(to: directory.appendingPathComponent("look.json"))
        
        // When
        let ended = try sut.run(arguments, in: directory)
        
        // Then
        #expect(ended.status == status, "\(ended)")
        #expect(output.isEmpty ? ended.output.isEmpty : ended.output.hasPrefix(output), "\(ended)")
        #expect(ended.error.isEmpty == (status != 64), "\(ended)")
    }
    
    @Test("the version is the one of the manifest")
    func tellsItsVersion() throws {
        defer { cleanUp() }
        
        // Given
        let manifest = URL(fileURLWithPath: #filePath)
            .appending(path: "../../../../../manifest.toml")
            .standardized
        
        // When
        let ended = try sut.run(["--version"], in: directory)
        
        // Then
        #expect(ended.status == 0)
        #expect(try String(contentsOf: manifest, encoding: .utf8).contains("\nversion = \"\(ended.output.trimmingCharacters(in: .newlines))\"\n"))
    }
    
    /// It takes the lock and reads no window: a verb of the screen is refused before the
    /// permissions are looked at.
    @Test("a run on the Mac reads its scenario from standard input and is refused what a Mac does not do")
    func aRunOnTheMacReadsStandardInput() throws {
        defer { cleanUp() }
        
        // Given
        // When
        let ended = try sut.run(
            ["run", "-", "--udid", "mac", "--json"],
            input: Data(Self.home.utf8),
            environment: ["DIGIT_LOCK_DIR": directory.path]
        )
        
        // Then
        let report = try #require(try JSONSerialization.jsonObject(with: Data(ended.output.utf8)) as? [String: Any], "\(ended)")
        
        #expect(ended.status == 1)
        #expect(report["scenario"] as? String == "Home")
        #expect(report["refused"] as? String == "unsupported_device")
    }
    
    @Test("a draft is not written from the Mac, by lines or by its input", arguments: [[], ["--record-input"]])
    func aDraftIsNotOfTheMac(_ options: [String]) throws {
        defer { cleanUp() }
        
        // Given
        let file = directory.appendingPathComponent("draft.yaml")
        
        // When
        let ended = try sut.run(["draft", "--udid", "mac", "--output", file.path] + options)
        
        // Then
        #expect(ended.status == 64)
        #expect(ended.error.contains("draft is for a simulator"), "\(ended)")
        #expect(!FileManager.default.fileExists(atPath: file.path))
    }
    
    // MARK: - Public
    // MARK: - Private
    private static let home = """
        name: Home
        uses: [Enact]
        procedures:
          main:
            access: public
            failing: anything
            body: [ { let: seen, value: { call: { procedure: look } } } ]
          shown:
            access: public
            const: true
            isolated: true
            parameters: [ screen: Enact.Screen ]
            returns: Bool
            result: { of: { count: { of: { ref: screen.elements }, filter: { closure: { parameters: [ one: Enact.Snapshot ], result: { of: { ref: one.label }, is: Home } } } } }, greater_than: 0 }
        """
    
    private func cleanUp() {
        try? FileManager.default.removeItem(at: directory)
    }
}
