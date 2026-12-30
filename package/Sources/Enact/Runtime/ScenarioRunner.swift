//
//  ScenarioRunner.swift
//  Enact
//
//  Created by JSilver on 10/31/26.
//

import Digit
import EnactWarp
import Foundation
import Warp

/// Runs a built scenario on one device and reports what it did. Before the
/// first statement it refuses a stop no statement answers to, a device that
/// does none of what the scenario can ask, a permission it does not have for it,
/// and a device another run holds.
struct ScenarioRunner: Sendable {
    // MARK: - Property
    let vocabulary: EnactVocabulary
    
    // MARK: - Initializer
    init(vocabulary: EnactVocabulary) {
        self.vocabulary = vocabulary
    }
    
    // MARK: - Public
    func run(
        _ image: Image,
        entry: Warp.Name,
        arguments: [Warp.Name: Warp.Value] = [:],
        scenario: String,
        statements: StatementTree,
        device: Device,
        lock: DeviceLock,
        outputDirectory: OutputDirectory,
        stop: StopPoint? = nil,
        keepsCaughtEvidence: Bool = false,
        sink: Journal.Sink? = nil
    ) async -> Report {
        let journal = Journal(
            scenario: scenario,
            device: device.info.udid,
            vocabulary: Set(vocabulary.linkables.flatMap { module in module.procedures.keys.map(\.spelling) }),
            enums: Set(image.types.types.compactMap { declared, type in
                guard case .enum = type else { return nil }
                
                return declared
            }),
            sink: sink
        )
        
        // A stop is an address of the scenario's statement tree; whether the run
        // reaches it is the run's to say.
        let address = stop.map { stop in
            StatementAddress(stop.address.split(separator: "/", omittingEmptySubsequences: false).map(String.init))
        }
        
        let asked: [DeviceRequest: Set<String>]
        
        do {
            asked = try NativeTable().requests(reachedFrom: entry, in: image)
        } catch {
            return journal.refuse(.loadFailed, "\(error)")
        }
        
        // What this device and this scenario cannot do, asked once the lock file
        // has opened: a lock file that does not open is refused before it, and a
        // device that is held after it.
        let refusal = { () async throws -> Report? in
            let unsupported = try await unsupportedRequest(among: asked, on: device)
            
            if let stop, let address, !statements.contains(address) {
                return journal.refuse(.stopUnknown, unknownStop(stop, at: address, in: statements, of: scenario))
            }
            
            if let unsupported { return journal.refuse(.unsupportedDevice, unsupported) }
            
            let missing = device.missingPermissions(for: Set(asked.keys.map(\.operation)))
            
            return missing.isEmpty ? nil : journal.refuse(.permissionMissing, "\(DigitError.permissionMissing(missing))")
        }
        
        do {
            do {
                return try await lock.withExclusiveAccess(to: device.info.udid) {
                    if let refused = try await refusal() { return refused }
                    
                    return await carry(
                        image,
                        entry: entry,
                        arguments: arguments,
                        journal: journal,
                        environment: EnactEnvironment(device: device, outputDirectory: outputDirectory),
                        stop: stop,
                        at: address,
                        keepsCaughtEvidence: keepsCaughtEvidence
                    )
                }
            } catch DigitError.deviceBusy {
                return try await refusal() ?? journal.refuse(.deviceBusy, "\(device.info.udid) is held by another run")
            }
        } catch {
            return journal.refuse(.deviceUnavailable, "\(error)")
        }
    }
    
    /// Writes the report into the out dir and says where, or why it could not.
    func written(_ report: Report, in outputDirectory: OutputDirectory) async -> Report {
        var written = report
        
        do {
            try await outputDirectory.write("report", pathExtension: "json") { destination in
                written.reportPath = destination.path
                try Data(written.json().utf8).write(to: destination)
            }
        } catch {
            written.reportPath = nil
            written.lostReport = StepFailure(failing: error).detail
        }
        
        return written
    }
    
    // MARK: - Private
    /// The first operation the scenario can ask for that the device does not
    /// support, or does not do to what it is asked of, as a refusal says it.
    private func unsupportedRequest(
        among asked: [DeviceRequest: Set<String>],
        on device: Device
    ) async throws -> String? {
        let requests = asked
            .sorted { one, other in one.key.operation.rawValue < other.key.operation.rawValue }
            .map { request, verbs in
                (request: request, named: "\(verbs.sorted().joined(separator: ", ")): \(request.operation.rawValue)")
            }
        
        for (request, named) in requests where try await !device.supports(request.operation) {
            return "\(named) is not available on this device"
        }
        
        for (request, named) in requests {
            guard
                let surface = request.surface,
                try await !device.supports(request.operation, on: surface)
            else { continue }
            
            return switch surface {
            case .screen:
                "\(named) is of a window on this device, and is asked of a screen"
            
            case .window:
                "\(named) is of the screen on this device, and is asked of a window"
            }
        }
        
        return nil
    }
    
    /// Names the addresses that end in the same statement, as a stop written
    /// short of where it stands.
    private func unknownStop(
        _ stop: StopPoint,
        at address: StatementAddress,
        in statements: StatementTree,
        of scenario: String
    ) -> String {
        let option = stop.before ? "--stop-before" : "--stop-at"
        let refusal = "\(option) \(stop.address): no statement of \(scenario) is known to stand at this address"
        
        guard let last = address.segments.last else { return refusal }
        
        let named = statements.addresses(named: last).map(\.description)
        
        guard !named.isEmpty else { return refusal }
        
        return refusal + ". Statements named '\(last)': " + named.joined(separator: ", ")
    }
    
    private func carry(
        _ image: Image,
        entry: Warp.Name,
        arguments: [Warp.Name: Warp.Value],
        journal: Journal,
        environment: EnactEnvironment,
        stop: StopPoint?,
        at address: StatementAddress?,
        keepsCaughtEvidence: Bool
    ) async -> Report {
        let running = RunningTask()
        
        journal.bound(
            at: address,
            before: stop?.before ?? false,
            witness: {
                let given = environment.windows.count
                
                return { address in await evidence(at: address, in: environment, since: given) }
            },
            discard: keepsCaughtEvidence ? nil : Self.remove,
            stop: { running.cancel() }
        )
        journal.began()
        
        var ran: Result<Warp.Value, any Error> = .failure(CancellationError())
        
        // A verb lets go of what it presses, so only what it could not is left, and the
        // run has ended as it did whether or not that is let go of.
        try? await environment.device.releasingInput {
            ran = await running.run {
                try await Executor(observer: journal, environment: environment).run(image, entry: entry, arguments: arguments)
            }
        }
        
        journal.ended()
        
        let reached = journal.reachedStop
        let ending: (outcome: Report.Outcome, detail: String?, result: Warp.Value?)
        
        // A run that came to its stop is over there, however it came apart
        // after it.
        switch ran {
        case _ where reached:
            ending = (outcome: .completed, detail: nil, result: nil)
        
        case let .success(value):
            ending = (outcome: .completed, detail: nil, result: value)
        
        case let .failure(error):
            let failure = StepFailure(failing: error)
            
            ending = (outcome: .aborted, detail: "\(failure.kind.rawValue): \(failure.detail)", result: nil)
        }
        
        return journal.finish(
            outcome: ending.outcome,
            detail: ending.detail,
            result: ending.result,
            recordings: environment.recordings.landed,
            lostRecordings: environment.recordings.lost,
            stop: stop.map { stop in Report.Stop(at: stop.address, before: stop.before, reached: reached) }
        )
    }
    
    @Sendable private static func remove(_ paths: [String]) {
        for path in paths { try? FileManager.default.removeItem(atPath: path) }
    }
    
    /// What the screen showed when a statement failed: a screenshot, and the
    /// look a scenario would have read with a summary of it, each in the out dir
    /// under the statement's address. On a Mac it is of the last window a verb of the
    /// statement was given, more than the count there was as the statement started.
    private func evidence(
        at address: String,
        in environment: EnactEnvironment,
        since given: Int
    ) async -> StepReport.Evidence? {
        let window = environment.windows.last(since: given)
        
        let stem = "failed-" + address.replacingOccurrences(of: "/", with: "-")
        var screenshot: String?
        var written: String?
        var seen: Look?
        
        if let image = try? await environment.device.run(ScreenshotOperator(window: window?.number, format: .png)) {
            screenshot = try? await environment.outputDirectory.write(stem, pathExtension: "png") { destination in
                try image.write(to: destination)
                
                return destination.path
            }
        }
        
        let screen = try? await environment.device.run(DescribeScreenOperator(window: window?.number))
        let tree = try? await environment.device.run(DescribeUIOperator(window: window?.number))
        
        if let screen, let tree {
            let look = Look(screen: screen, tree: tree, window: window)
            let encoder = JSONEncoder()
            
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            seen = look
            written = try? await environment.outputDirectory.write(stem, pathExtension: "json") { destination in
                try encoder.encode(look).write(to: destination)
                
                return destination.path
            }
        }
        
        guard screenshot != nil || seen != nil else { return nil }
        
        return StepReport.Evidence(screenshot: screenshot, look: written, summary: seen.map(ScreenSummary.init))
    }
}
