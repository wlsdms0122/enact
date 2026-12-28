//
//  Run.swift
//  EnactCLI
//
//  Created by JSilver on 8/16/26.
//

import ArgumentParser
import Digit
import DigitCLI
import Enact
import Foundation

struct Run: AsyncParsableCommand {
    // MARK: - Property
    static let configuration = CommandConfiguration(
        commandName: "run",
        abstract: "Carry out a scenario on a device.",
        discussion: """
            The device is held for the whole run: a scenario is one sequence, \
            and it is not one if someone else's tap can land in the middle of \
            it. A device already held is reported busy rather than waited for.
            
            Prints the report on every path: the outcome, the failures and \
            the statements they happened in. --verbose prints every step; --json \
            asks for either of those as JSON rather than the plain form. \
            --report leaves the whole record in --out-dir whatever is printed, \
            for a run that is worth reading again and cannot be repeated.
            
            Exits 0 when the run finished, nothing failed and the record \
            --report asks for was written, and 1 otherwise; the report says \
            which. That is this command's reading of the report, not the engine's: what counts as \
            success depends on what the scenario is being used for, so the \
            engine reports and does not judge.
            """
    )
    
    @OptionGroup var scenario: ScenarioOption
    
    @Option(name: .customLong("udid"), help: "The device: its udid, booted for the simulator that is, or mac for this Mac.")
    var udid: String
    
    @Option(name: .customLong("out-dir"), help: "Where screenshots, videos, logs and failure dumps land.")
    var outputDirectory: String = NSTemporaryDirectory() + "enact"
    
    @Option(name: .customLong("input"), help: "An input, as name=value. Repeatable.")
    var inputs: [Input] = []
    
    @Option(
        name: .customLong("stop-at"),
        help: "The last statement to carry out, by its address; the run ends there the first time it is reached."
    )
    var stopAt: String?
    
    @Option(
        name: .customLong("stop-before"),
        help: "The first statement not to carry out, by its address; the run ends before it the first time it is reached."
    )
    var stopBefore: String?
    
    @Flag(
        name: .customLong("keep-caught-evidence"),
        help: "Keep the screenshot and look a failure left where a try caught it; by default they go with it."
    )
    var keepCaughtEvidence = false
    
    @Flag(
        name: .customLong("stream"),
        help: "Emit journal events as NDJSON on stderr while the run goes."
    )
    var stream = false
    
    @Flag(
        name: .shortAndLong,
        help: "Print every statement, not only the failures and what they were inside."
    )
    var verbose = false
    
    @Flag(
        name: .customLong("report"),
        help: "Write the whole record to --out-dir as report.json."
    )
    var report = false
    
    @OptionGroup var output: OutputOption
    
    // MARK: - Initializer
    // MARK: - Public
    func validate() throws {
        guard stopAt == nil || stopBefore == nil else {
            throw ArgumentParser.ValidationError("--stop-at and --stop-before: give one stop")
        }
    }
    
    func run() async throws {
        try await DeviceOption.becomeResponsible(for: udid)
        
        let inputs = try Self.read(inputs)
        let stop = stopAt.map(StopPoint.after) ?? stopBefore.map(StopPoint.before)
        
        // A signal is held for the run to end by once there is a run. One that
        // comes while the scenario is read from standard input ends the command.
        SignalWaiter.restoreDefaults()
        
        let entry = try scenario.entry()
        let signals = SignalWaiter()
        defer { signals.disarm() }
        
        var events: Journal.Sink?
        
        if stream {
            signal(SIGPIPE, SIG_IGN)
            
            events = { event in
                let line = ((try? event.json()) ?? #"{"event":"unwritable"}"#) + "\n"
                let bytes = Array(line.utf8)
                
                bytes.withUnsafeBufferPointer { buffer in
                    guard let start = buffer.baseAddress else { return }
                    
                    var sent = 0
                    
                    while sent < buffer.count {
                        let wrote = write(
                            STDERR_FILENO,
                            start + sent,
                            buffer.count - sent
                        )
                        
                        guard wrote > 0 else { return }
                        
                        sent += wrote
                    }
                }
            }
        }
        
        let engine = try Engine()
        let work = Task { [entry, udid, outputDirectory, stop, report, keepCaughtEvidence] in
            await engine.run(
                entry.root,
                store: entry.store,
                udid: udid,
                inputs: inputs,
                outputDirectory: URL(fileURLWithPath: outputDirectory, isDirectory: true),
                stop: stop,
                keepsCaughtEvidence: keepCaughtEvidence,
                events: events,
                record: report
            )
        }
        
        let onSignal = Task {
            await signals.wait()
            work.cancel()
        }
        defer { onSignal.cancel() }
        
        let done = await work.value
        
        let shown = verbose ? done : done.digest
        
        print(output.json ? try shown.json() : shown.plain)
        
        if !Self.succeeded(done) { throw ExitCode(1) }
    }
    
    /// Whether the command did what it was asked: the run completed, nothing
    /// failed, and no record it was to leave was lost.
    static func succeeded(_ done: Report) -> Bool {
        done.outcome == .completed && done.failures.isEmpty && done.lostReport == nil
    }
    
    static func read(_ written: [Input]) throws -> [String: String] {
        try written.reduce(into: [:]) { given, one in
            guard given[one.name] == nil else {
                throw ArgumentParser.ValidationError("--input \(one.name): given more than once")
            }
            
            given[one.name] = one.text
        }
    }
    
    // MARK: - Private
}
