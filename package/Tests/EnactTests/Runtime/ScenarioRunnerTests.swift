//
//  ScenarioRunnerTests.swift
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

@Suite("A runner refuses what cannot run, runs the rest and reports it")
struct ScenarioRunnerTests {
    private final class DeafBackend: DeviceBackend, @unchecked Sendable {
        // MARK: - Property
        let info = DeviceInfo(udid: "udid-deaf", name: "stub", osVersion: "iOS 26.0", state: .booted)
        
        var dispatchTable: DispatchTable { DispatchTable([]) }
        
        // MARK: - Initializer
        // MARK: - Public
        func supports(_: Digit.Operation) async throws -> Bool { true }
        
        // MARK: - Private
    }
    
    // MARK: - Property
    private let threeSteps = scenarioFile("""
    failing: anything
    body:
      - let: one
        value: { call: { procedure: type_text, arguments: { text: a } } }
      - let: two
        value: { call: { procedure: type_text, arguments: { text: b } } }
      - let: three
        value: { call: { procedure: type_text, arguments: { text: c } } }
    """)
    
    // MARK: - Initializer
    // MARK: - Test
    @Test("--stop-at ends the run after the statement it names")
    func aStopEndsTheRun() async throws {
        // Given
        let sut = try DeviceStage()
        
        // When
        let report = try await sut.report(threeSteps, stop: .after("two"))
        
        // Then
        #expect(report.outcome == .completed)
        #expect(report.stop?.reached == true)
        #expect(report.failures.isEmpty)
        #expect(sut.backend.performed.count == 2)
    }
    
    @Test("--stop-before ends the run before the statement it names, which stays out of the record")
    func aStopBeforeEndsTheRunBeforeIt() async throws {
        // Given
        let sut = try DeviceStage()
        
        // When
        let report = try await sut.report(threeSteps, stop: .before("two"))
        
        // Then
        #expect(report.outcome == .completed)
        #expect(report.stop?.reached == true)
        #expect(report.stop?.before == true)
        #expect(report.failures.isEmpty)
        #expect(report.steps.map(\.path) == ["one"])
        #expect(sut.backend.performed.count == 1)
    }
    
    @Test("a stop before a statement that calls a procedure runs nothing of the procedure")
    func aStopBeforeACallRunsNothingOfIt() async throws {
        // Given
        let sut = try DeviceStage()
        let text = """
        uses: [Enact]
        procedures:
          main:
            access: public
            failing: anything
            body:
              - let: pay
                value: { call: { procedure: send } }
          send:
            failing: anything
            body:
              - let: amount
                value: { call: { procedure: type_text, arguments: { text: a } } }
        """
        
        // When
        let report = try await sut.report(text, stop: .before("pay"))
        
        // Then
        #expect(report.outcome == .completed)
        #expect(report.stop?.reached == true)
        #expect(report.steps.isEmpty)
        #expect(sut.backend.performed.isEmpty)
    }
    
    @Test("a run stopped at its last statement has no result, as one stopped at any other has none", arguments: ["two", "three"])
    func aStoppedRunHasNoResult(_ address: String) async throws {
        // Given
        let sut = try DeviceStage()
        
        // When
        let report = try await sut.report(threeSteps, stop: .after(address))
        
        // Then
        #expect(report.stop?.reached == true)
        #expect(report.result == nil)
        #expect(try !report.json().contains("\"result\""))
    }
    
    @Test("a stop at a return that only says a value is reached, where the run goes on after it and where it ends", arguments: [
        ("made/[0]", 0),
        ("[2]", 1)
    ])
    func aStopAtAReturnIsReached(_ address: String, _ performed: Int) async throws {
        // Given
        let sut = try DeviceStage()
        let text = """
        uses: [Enact]
        procedures:
          main:
            access: public
            returns: Int
            failing: anything
            body:
              - let: made
                value: { call: { procedure: number } }
              - let: pay
                value: { call: { procedure: type_text, arguments: { text: a } } }
            result: { ref: made }
          number:
            returns: Int
            result: 1
        """
        
        // When
        let report = try await sut.report(text, stop: .after(address))
        
        // Then
        #expect(report.outcome == .completed)
        #expect(report.stop?.reached == true)
        #expect(report.result == nil)
        #expect(sut.backend.performed.count == performed)
    }
    
    @Test("a video lost after the stop is reported lost, and is no failure of the run")
    func aVideoLostAfterTheStopFailsNothing() async throws {
        // Given
        let sut = try DeviceStage(closing: NSError(domain: "FBSimulatorError", code: 2))
        let text = scenarioFile("""
        failing: anything
        body:
          - let: recorded
            value: { call: { procedure: record, arguments: { name: walk, body: { closure: { returns: Int, body: [ { let: inner, value: 1 } ], result: 1 } } } } }
        """)
        
        // When
        let report = try await sut.report(text, stop: .after("recorded/[1]"))
        
        // Then
        #expect(report.outcome == .completed)
        #expect(report.stop?.reached == true)
        #expect(report.failures.isEmpty)
        #expect(report.lostRecordings.count == 1)
    }
    
    @Test("what is left down is let go of once, where a run ends and where a stop ends it", arguments: [nil, "two"] as [String?])
    func aRunLetsGoOnce(_ address: String?) async throws {
        // Given
        let sut = try DeviceStage()
        
        // When
        _ = try await sut.report(threeSteps, stop: address.map { address in .after(address) })
        
        // Then
        #expect(sut.backend.releases == 1)
    }
    
    @Test("an interrupted run is aborted, starts no further operation and keeps no evidence", .timeLimit(.minutes(1)))
    func anInterruptedRunIsAborted() async throws {
        // Given
        let sut = try DeviceStage()
        let text = scenarioFile("""
        failing: anything
        body:
          - let: one
            value: { call: { procedure: type_text, arguments: { text: a } } }
          - let: wait
            value: { call: { procedure: sleep, arguments: { sec: 600, because: the run is interrupted here } } }
          - let: two
            value: { call: { procedure: type_text, arguments: { text: b } } }
        """)
        let heard = Heard()
        let running = Task {
            try await sut.report(text, sink: { event in heard.append("\(event.event) \(event.path ?? "")") })
        }
        
        while !heard.events.contains("step_begin wait") { try await Task.sleep(for: .milliseconds(5)) }
        
        // When
        running.cancel()
        
        let report = try await running.value
        
        // Then
        #expect(report.outcome == .aborted)
        #expect(report.detail?.hasPrefix("interrupted") == true, "\(report.detail ?? "")")
        #expect(report.steps.map(\.path) == ["one", "wait"])
        #expect(report.steps.last?.failure?.kind == .interrupted)
        #expect(report.steps.last?.evidence == nil)
        #expect(sut.backend.performed.count == 1)
    }
    
    @Test("a lock file that does not open is refused before a stop the scenario does not have")
    func aLockFileThatDoesNotOpenComesFirst() async throws {
        // Given
        let sut = try DeviceStage()
        
        // When
        let report = try await sut.report(
            threeSteps,
            stop: .after("nowhere"),
            lock: DeviceLock(directory: URL(fileURLWithPath: "/dev/null/lock", isDirectory: true))
        )
        
        // Then
        #expect(report.refused == .deviceUnavailable)
        #expect(sut.backend.performed.isEmpty)
    }
    
    @Test("a stop the scenario does not have is refused before a device another run holds")
    func anUnknownStopComesBeforeABusyDevice() async throws {
        // Given
        let sut = try DeviceStage()
        let lock = DeviceLock(directory: sut.directory.appendingPathComponent("held"))
        
        // When
        let report = try await lock.withExclusiveAccess(to: "udid-enact") {
            try await sut.report(threeSteps, stop: .after("nowhere"), lock: lock)
        }
        
        // Then
        #expect(report.refused == .stopUnknown)
    }
    
    @Test("a stop in a branch nobody takes never arrives, and the run goes to its end")
    func aStopInAnUntakenBranchNeverArrives() async throws {
        // Given
        let sut = try DeviceStage()
        let text = scenarioFile("""
        failing: anything
        body:
          - value:
              cases:
                - when: false
                  then:
                    - let: hidden
                      value: { call: { procedure: type_text, arguments: { text: a } } }
          - let: after
            value: { call: { procedure: type_text, arguments: { text: b } } }
        """)
        
        // When
        let report = try await sut.report(text, stop: .after("[0]/hidden"))
        
        // Then
        #expect(report.outcome == .completed)
        #expect(report.stop?.reached == false)
        #expect(sut.backend.performed.count == 1)
    }
    
    @Test(
        "a stop at an address the scenario's statement tree does not have is refused before the run",
        arguments: ["tow", "[9]", "/two", "two/", "two/one"]
    )
    func anUnknownStopIsRefused(_ address: String) async throws {
        // Given
        let sut = try DeviceStage()
        
        // When
        let report = try await sut.report(threeSteps, stop: .after(address))
        
        // Then
        #expect(report.outcome == .refused)
        #expect(report.refused == .stopUnknown)
        #expect(sut.backend.performed.isEmpty)
    }
    
    @Test("a stop written short of its address is refused with the addresses of the statement it names")
    func aShortStopNamesWhereItStands() async throws {
        // Given
        let sut = try DeviceStage()
        let text = scenarioFile("""
        failing: anything
        body:
          - let: outer
            value:
              try:
                body:
                  - let: inner
                    value: { call: { procedure: type_text, arguments: { text: a } } }
                catch:
                  - let: caught
                    value: 1
        """)
        
        // When
        let report = try await sut.report(text, stop: .after("inner"))
        
        // Then
        #expect(report.refused == .stopUnknown)
        #expect(report.detail?.hasSuffix("Statements named 'inner': outer/inner") == true, "\(report.detail ?? "")")
        #expect(sut.backend.performed.isEmpty)
    }
    
    @Test("a device that does none of what the scenario can ask is refused before the run")
    func anUnsupportedDeviceIsRefused() async throws {
        // Given
        let directory = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
            .appendingPathComponent("enact-test-\(UUID().uuidString)", isDirectory: true)
        let lock = DeviceLock(directory: directory)
        let device = Device(backend: DeafBackend(), lock: lock)
        
        defer { try? FileManager.default.removeItem(at: directory) }
        
        // When
        let report = await ScenarioRunner(vocabulary: try EnactVocabulary.shipped.get()).run(
            try await image(of: threeSteps),
            entry: entry,
            scenario: "test",
            statements: try statements(of: threeSteps),
            device: device,
            lock: lock,
            outputDirectory: OutputDirectory(url: directory)
        )
        
        // Then
        #expect(report.refused == .unsupportedDevice)
        #expect(report.detail?.contains("type_text") == true)
    }
    
    @Test("a device another run holds is refused")
    func aBusyDeviceIsRefused() async throws {
        // Given
        let sut = try DeviceStage()
        let lock = DeviceLock(directory: sut.directory.appendingPathComponent("held"))
        
        // When
        let report = try await lock.withExclusiveAccess(to: "udid-enact") {
            try await sut.report(threeSteps, lock: lock)
        }
        
        // Then
        #expect(report.refused == .deviceBusy)
        #expect(sut.backend.performed.isEmpty)
    }
    
    @Test("a failed statement leaves what the screen showed, and a video the run landed is listed")
    func aRunLeavesItsEvidenceAndVideos() async throws {
        // Given
        let sut = try DeviceStage()
        let text = scenarioFile("""
        failing: anything
        body:
          - let: recorded
            value: { call: { procedure: record, arguments: { name: walk, body: { closure: { returns: Int, result: 1 } } } } }
          - let: wait
            value: { call: { procedure: sleep, arguments: { sec: -1, because: never } } }
        """)
        
        // When
        let report = try await sut.report(text)
        
        // Then
        let evidence = try #require(report.steps.last?.evidence)
        
        #expect(report.recordings.map { path in URL(fileURLWithPath: path).lastPathComponent } == ["walk.mp4"])
        #expect(evidence.screenshot.map { path in URL(fileURLWithPath: path).lastPathComponent } == "failed-wait.png")
        #expect(evidence.look.map { path in URL(fileURLWithPath: path).lastPathComponent } == "failed-wait.json")
    }
    
    @Test("a failed statement's evidence sums up the screen: its headings, buttons and fields, by label or else value")
    func evidenceSumsUpTheScreen() async throws {
        // Given
        let sut = try DeviceStage(elements: [
            Element(label: "Transfer", role: .heading, frame: Element.Frame(x: 0, y: 0, width: 400, height: 40)),
            Element(label: "Amount", value: "0", role: .field, frame: Element.Frame(x: 0, y: 60, width: 400, height: 40)),
            Element(label: "", value: "Memo", role: .field, frame: Element.Frame(x: 0, y: 110, width: 400, height: 40)),
            Element(label: "Send\nnow", role: .button, frame: Element.Frame(x: 0, y: 700, width: 400, height: 40)),
            Element(label: "Balance", role: .text, frame: Element.Frame(x: 0, y: 160, width: 400, height: 20))
        ])
        let text = scenarioFile("""
        failing: anything
        body:
          - let: wait
            value: { call: { procedure: sleep, arguments: { sec: -1, because: never } } }
        """)
        
        // When
        let report = try await sut.report(text)
        
        // Then
        let summary = try #require(report.steps.last?.evidence?.summary)
        
        #expect(summary.headings == ["Transfer"])
        #expect(summary.buttons == ["Send\nnow"])
        #expect(summary.fields == ["Amount", "Memo"])
        #expect(report.plain.contains("screen  heading 'Transfer' · button 'Send now' · field 'Amount', 'Memo'"), "\(report.plain)")
    }
    
    @Test("a failure a try caught leaves no evidence, unless the run keeps it", arguments: [false, true])
    func aCaughtFailureLeavesNoEvidence(_ keeps: Bool) async throws {
        // Given
        let sut = try DeviceStage()
        let text = scenarioFile("""
        failing: anything
        body:
          - let: tried
            value:
              try:
                body:
                  - let: wait
                    value: { call: { procedure: sleep, arguments: { sec: -1, because: never } } }
                catch:
                  - let: noted
                    value: 1
        """)
        
        // When
        let report = try await sut.report(text, keepsCaughtEvidence: keeps)
        
        // Then
        let tried = try #require(report.steps.first)
        let wait = try #require(tried.steps?.first { step in step.id == "wait" })
        
        #expect(tried.rescued == true)
        #expect(wait.status == .failed)
        #expect((wait.evidence != nil) == keeps)
    }
    
    @Test("a video the run lost is reported lost, with why, and not listed with the videos it landed")
    func aLostVideoIsInTheReport() async throws {
        // Given
        let sut = try DeviceStage(closing: NSError(domain: "FBSimulatorError", code: 2))
        let failing = "{ call: { procedure: sleep, arguments: { sec: -1, because: never } } }"
        let text = scenarioFile("""
        failing: anything
        body:
          - let: recorded
            value: { call: { procedure: record, arguments: { name: walk, body: { closure: { failing: anything, result: \(failing) } } } } }
        """)
        
        // When
        let report = try await sut.report(text)
        
        // Then
        #expect(report.recordings.isEmpty)
        #expect(report.lostRecordings.map { lost in URL(fileURLWithPath: lost.path).lastPathComponent } == ["walk.mp4"])
        #expect(report.plain.contains("lost      "), "\(report.plain)")
    }
    
    @Test("a report written into the out dir says where it is")
    func aWrittenReportSaysWhere() async throws {
        // Given
        let directory = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
            .appendingPathComponent("enact-test-\(UUID().uuidString)", isDirectory: true)
        let sut = ScenarioRunner(vocabulary: try EnactVocabulary.shipped.get())
        let report = Report.refusing(.loadFailed, "nothing", scenario: "test")
        
        defer { try? FileManager.default.removeItem(at: directory) }
        
        // When
        let written = await sut.written(report, in: OutputDirectory(url: directory))
        
        // Then
        let path = try #require(written.reportPath)
        
        #expect(path == directory.appendingPathComponent("report.json").path)
        #expect(FileManager.default.fileExists(atPath: path))
    }
    
    @Test("a report that cannot be written into the out dir says why, and how the run ended stays as it was")
    func aReportNotWrittenSaysWhy() async throws {
        // Given
        let file = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true).appendingPathComponent("enact-test-\(UUID().uuidString)")
        let sut = ScenarioRunner(vocabulary: try EnactVocabulary.shipped.get())
        let report = Report(scenario: "test", device: "d", outcome: .completed, failures: [], durationMs: 1, steps: [], result: nil, recordings: [])
        
        defer { try? FileManager.default.removeItem(at: file) }
        
        try Data().write(to: file)
        
        // When
        let written = await sut.written(report, in: OutputDirectory(url: file))
        
        // Then
        let json = try written.json()
        
        #expect(json.contains(#""lostReport":"cannot write 'report' in --out-dir: "#), "\(json)")
        #expect(!json.contains("reportPath"))
        #expect(json.contains(#""outcome":"completed""#))
        #expect(written.failures.isEmpty)
        #expect(written.plain.contains("  lost      the report: cannot write 'report' in --out-dir: "), "\(written.plain)")
    }
    
    // MARK: - Public
    // MARK: - Private
}
