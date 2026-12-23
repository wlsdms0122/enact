//
//  Engine.swift
//  Enact
//
//  Created by JSilver on 10/31/26.
//

import Digit
import EnactWarp
import Foundation
import Warp

// Builds scenarios over Enact's vocabulary and runs them on a device. It
// reports what a run did and does not judge it: what counts as success
// depends on what the scenario is used for.
public struct Engine: Sendable {
    // MARK: - Property
    private let builder: ScenarioBuilder
    
    // MARK: - Initializer
    public init() throws {
        self.builder = ScenarioBuilder(vocabulary: try EnactVocabulary())
    }
    
    // MARK: - Public
    // The scenario and every one it reaches in the store, read and built as a
    // run reads and builds them first.
    public func check(_ root: ScenarioRoot, store: ScenarioStore) async throws -> Scenario {
        try await Scenario(root: root, loader: ScenarioLoader(vocabulary: builder.vocabulary, store: store), builder: builder)
    }
    
    // The query of a screen under its qualified name, `Module.procedure`,
    // from the scenario of that module and every one it reaches.
    public func query(_ name: String, store: ScenarioStore) async throws -> ScreenQuery {
        guard let dot = name.firstIndex(of: ".") else {
            throw QueryRefused("\(name) names no module: a query is named as Module.procedure")
        }
        
        return try ScreenQuery(named: name, in: try await check(.named(String(name[..<dot])), store: store))
    }
    
    // What a query answers of a look written down, as a failure leaves one.
    public func answer(_ query: ScreenQuery, of look: Data) async throws -> String {
        try await query.answer(of: try JSONDecoder().decode(Look.self, from: look)).description
    }
    
    public func run(
        _ root: ScenarioRoot,
        store: ScenarioStore,
        udid: String,
        inputs: [String: String] = [:],
        outputDirectory: URL,
        stop: StopPoint? = nil,
        keepsCaughtEvidence: Bool = false,
        events: Journal.Sink? = nil,
        record: Bool = false
    ) async -> Report {
        let refusing = Journal(scenario: root.name, device: udid, vocabulary: [], enums: [], sink: events)
        let directory = OutputDirectory(url: outputDirectory)
        let runner = ScenarioRunner(vocabulary: builder.vocabulary)
        let scenario: Scenario
        let arguments: [Warp.Name: Warp.Value]
        let device: Device
        
        do {
            scenario = try await check(root, store: store)
        } catch {
            return await finished(refusing.refuse(.loadFailed, "\(error)"), record: record, in: directory, by: runner)
        }
        
        guard let entry = scenario.entry else {
            let missing = ScenarioLookupError.entryMissing(name: root.name)
            
            return await finished(refusing.refuse(.loadFailed, "\(missing)"), record: record, in: directory, by: runner)
        }
        
        do {
            arguments = try entry.arguments(from: inputs)
        } catch {
            return await finished(refusing.refuse(.inputsRejected, "\(error)"), record: record, in: directory, by: runner)
        }
        
        do {
            let devices = DeviceSet()
            
            try devices.loadFrameworks()
            device = try devices.open(udid: try devices.resolve(udid: udid))
        } catch {
            return await finished(refusing.refuse(.deviceUnavailable, "\(error)"), record: record, in: directory, by: runner)
        }
        
        let report = await runner.run(
            scenario.image,
            entry: entry.name,
            arguments: arguments,
            scenario: root.name,
            statements: entry.statements,
            device: device,
            lock: DeviceLock(),
            outputDirectory: directory,
            stop: stop,
            keepsCaughtEvidence: keepsCaughtEvidence,
            sink: events
        )
        
        return await finished(report, record: record, in: directory, by: runner)
    }
    
    // MARK: - Private
    private func finished(
        _ report: Report,
        record: Bool,
        in directory: OutputDirectory,
        by runner: ScenarioRunner
    ) async -> Report {
        record ? await runner.written(report, in: directory) : report
    }
}
