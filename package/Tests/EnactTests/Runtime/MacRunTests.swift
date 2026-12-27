//
//  MacRunTests.swift
//  EnactTests
//
//  Created by JSilver on 12/25/26.
//

@testable import Digit
@testable import Enact
@testable import EnactWarp
import Foundation
import Testing
import Warp

@Suite("A run on a Mac is of windows, by the permissions there are", .serialized)
struct MacRunTests {
    // MARK: - Property
    /// Types into window 7 and then into a window that is not there.
    private static let typesNowhere = scenarioFile("""
    failing: anything
    body:
      - let: first
        value: { call: { procedure: insert_text, arguments: { window: \(window(7)), text: a } } }
      - let: second
        value: { call: { procedure: insert_text, arguments: { window: \(window(12)), text: b } } }
    """)
    
    // MARK: - Initializer
    // MARK: - Test
    @Test("a scenario of a screen is refused on a Mac, and one of a window on a simulator, by the verbs that ask it", arguments: [
        ("look", nil, DeviceKind.mac, "look: describe-screen is of a window"),
        ("press_key", "{ key: a }", .mac, "press_key: press-key is of a window"),
        ("screenshot", nil, .mac, "screenshot: screenshot is of a window"),
        ("tap_point", "{ at: { struct: { x: 0, y: 0 } } }", .mac, "tap_point: tap is not available"),
        ("look_at", "{ window: \(window(7)) }", .simulator, "look_at: describe-screen is of the screen"),
        ("press_key_in", "{ window: \(window(7)), key: a }", .simulator, "press_key_in: press-key is of the screen"),
        ("insert_text", "{ window: \(window(7)), text: a }", .simulator, "insert_text: insert-text is not available"),
        ("windows", nil, .simulator, "windows: list-windows is not available")
    ])
    func refusesTheOtherSurface(_ verb: String, _ arguments: String?, _ kind: DeviceKind, _ detail: String) async throws {
        // Given
        let text = scenarioFile("""
        failing: anything
        body:
          - value: { call: { procedure: launch_app, arguments: { bundle_id: com.example.notes } } }
          - value: { call: { procedure: \(verb)\(arguments.map { written in ", arguments: \(written)" } ?? "") } }
        """)
        let mac = RecordingMac(permitted: [])
        let simulator = try DeviceStage()
        
        // When
        let report = switch kind {
        case .mac:
            try await run(text, on: mac)
        
        case .simulator:
            try await simulator.report(text)
        }
        
        // Then
        #expect(report.outcome == .refused)
        #expect(report.refused == .unsupportedDevice)
        #expect(report.detail?.hasPrefix(detail) == true, "\(report.detail ?? "")")
        #expect(mac.performed.isEmpty)
        #expect(simulator.backend.performed.isEmpty)
    }
    
    @Test("a run without a permission the scenario can need is refused by the name of each, before a busy Mac", arguments: [false, true])
    func refusesWithoutPermission(_ isHeld: Bool) async throws {
        // Given
        let sut = RecordingMac(permitted: [])
        let text = scenarioFile("""
        failing: anything
        body:
          - value: { call: { procedure: launch_app, arguments: { bundle_id: com.example.notes } } }
          - value: { cases: [ { when: false, then: [ { value: { call: { procedure: screenshot_of, arguments: { window: \(Self.window(7)) } } } } ] } ] }
        """)
        
        // When
        let report = try await run(text, on: sut, isHeld: isHeld)
        
        // Then
        #expect(report.refused == .permissionMissing)
        for name in ["control", "capture"] {
            #expect(report.detail?.contains(name) == true, "\(report.detail ?? "")")
        }
        #expect(try report.json().contains("\"refused\":\"permission_missing\""))
        #expect(sut.performed.isEmpty)
    }
    
    @Test("a run that needs no permission starts without any")
    func startsWithoutPermission() async throws {
        // Given
        let sut = RecordingMac(permitted: [])
        
        // When
        let report = try await run(
            scenarioFile("""
            failing: anything
            body: [ { value: { call: { procedure: launch_app, arguments: { bundle_id: com.example.notes } } } } ]
            """),
            on: sut
        )
        
        // Then
        #expect(report.outcome == .completed)
        #expect(sut.performed.count == 1)
    }
    
    @Test("the evidence of a statement is of the last window it was given, by itself, by a snapshot or by what ran under it", arguments: [
        ("{ call: { procedure: insert_text, arguments: { window: \(window(7)), text: \"\" } } }", 7),
        ("{ call: { procedure: click, arguments: { on: \(snapshot(in: 8)) } } }", 8),
        ("{ call: { procedure: wait_for_in, arguments: { window: \(window(9)), where: \(nothing), timeout: 0.1 } } }", 9),
        (
            "{ call: { procedure: repeat, arguments: { timeout: 0.1, body: { closure: { body: [ { value: { call: { procedure: look_at, arguments: { window: \(window(7)) } } } }, "
                + "{ value: { call: { procedure: look_at, arguments: { window: \(window(8)) } } } } ], result: null } }, "
                + "until: { closure: { parameters: [ held: Any ], result: false } } } } }",
            8
        )
    ])
    func keepsEvidenceOfTheWindow(_ failing: String, _ number: Int) async throws {
        // Given
        let sut = RecordingMac(permitted: Set(Permission.allCases))
        let text = scenarioFile("""
        failing: anything
        body:
          - value: { call: { procedure: insert_text, arguments: { window: \(Self.window(9)), text: a } } }
          - let: failing
            value: \(failing)
        """)
        
        // When
        let (report, kept) = try await runKeeping(text, on: sut)
        
        // Then
        let evidence = try #require(report.steps.last?.evidence, "\(report.detail ?? "")")
        
        #expect(report.failures == ["failing"])
        #expect(kept["failed-failing.png"] == Data("window \(number)".utf8))
        #expect(evidence.summary?.buttons == ["Save"])
        
        let look = try JSONDecoder().decode(Look.self, from: try #require(kept["failed-failing.json"]))
        
        #expect(look.window?.number == number)
        #expect(look.elements.first?.window?.number == number)
    }
    
    @Test("a statement that was given no window, or one that is not there, keeps no evidence", arguments: [
        typesNowhere,
        scenarioFile("""
        failing: anything
        body:
          - let: first
            value: { call: { procedure: insert_text, arguments: { window: \(window(7)), text: a } } }
          - let: second
            value: { call: { procedure: launch_app, arguments: { bundle_id: "" } } }
        """)
    ])
    func keepsNoEvidenceWithoutAWindow(_ text: String) async throws {
        // Given
        let sut = RecordingMac(permitted: Set(Permission.allCases))
        
        // When
        let (report, kept) = try await runKeeping(text, on: sut)
        
        // Then
        #expect(report.outcome == .aborted)
        #expect(report.failures == ["second"])
        #expect(report.steps.last?.evidence == nil)
        #expect(kept.isEmpty)
    }
    
    @Test("evidence leaves out the picture without Screen Recording, and refuses no run for it")
    func leavesOutThePicture() async throws {
        // Given
        let sut = RecordingMac(permitted: [.control])
        let text = scenarioFile("""
        failing: anything
        body: [ { let: failing, value: { call: { procedure: insert_text, arguments: { window: \(Self.window(7)), text: "" } } } } ]
        """)
        
        // When
        let (report, kept) = try await runKeeping(text, on: sut)
        
        // Then
        #expect(report.outcome == .aborted)
        #expect(report.steps.last?.failure?.kind == .argumentRefused)
        #expect(report.steps.last?.evidence?.screenshot == nil)
        #expect(Array(kept.keys) == ["failed-failing.json"])
    }
    
    // MARK: - Public
    // MARK: - Private
    private static let nothing = "{ closure: { parameters: [ one: Enact.Snapshot ], result: false } }"
    
    private static func window(_ number: Int) -> String {
        "{ struct: { number: \(number), bundle_id: null, title: null, frame: { struct: { x: 0, y: 0, width: 400, height: 800 } }, minimized: false, shown: true, key_window: false } }"
    }
    
    /// A disabled one, which a click is refused for.
    private static func snapshot(in number: Int) -> String {
        "{ struct: { id: null, label: Save, value: null, role: { case: button }, enabled: false, "
            + "selected: null, expanded: null, placeholder: null, help: null, mark: null, actions: [], "
            + "frame: { struct: { x: 0, y: 0, width: 80, height: 40 } }, track: null, index_path: [], window: \(window(number)) } }"
    }
    
    private func run(_ text: String, on backend: RecordingMac, isHeld: Bool = false) async throws -> Report {
        let directory = Self.directory()
        defer { try? FileManager.default.removeItem(at: directory) }
        
        return try await report(text, on: backend, in: directory, isHeld: isHeld)
    }
    
    /// The report, and what the run left in its out dir by the name of each file.
    private func runKeeping(_ text: String, on backend: RecordingMac) async throws -> (report: Report, kept: [String: Data]) {
        let directory = Self.directory()
        defer { try? FileManager.default.removeItem(at: directory) }
        
        let report = try await report(text, on: backend, in: directory)
        let files = (try? FileManager.default.contentsOfDirectory(at: Self.out(directory), includingPropertiesForKeys: nil)) ?? []
        
        return (report, try files.reduce(into: [:]) { kept, file in kept[file.lastPathComponent] = try Data(contentsOf: file) })
    }
    
    private func report(_ text: String, on backend: RecordingMac, in directory: URL, isHeld: Bool = false) async throws -> Report {
        let lock = DeviceLock(directory: directory.appendingPathComponent("lock"))
        let image = try await image(of: text)
        let statements = try statements(of: text)
        let runner = ScenarioRunner(vocabulary: try EnactVocabulary.shipped.get())
        let run = {
            await runner.run(
                image,
                entry: entry,
                scenario: "test",
                statements: statements,
                device: Device(backend: backend, lock: lock),
                lock: lock,
                outputDirectory: OutputDirectory(url: Self.out(directory))
            )
        }
        
        return isHeld ? try await lock.withExclusiveAccess(to: backend.info.udid, run) : await run()
    }
    
    private static func directory() -> URL {
        URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
            .appendingPathComponent("enact-test-\(UUID().uuidString)", isDirectory: true)
    }
    
    private static func out(_ directory: URL) -> URL { directory.appendingPathComponent("out") }
}
