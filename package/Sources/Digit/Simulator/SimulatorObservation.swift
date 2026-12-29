//
//  SimulatorObservation.swift
//  Digit
//
//  Created by JSilver on 8/16/26.
//

import FBControlCore
import FBSimulatorAX
import FBSimulatorControl
import FBSimulatorVideo
import FBVideoCore
import Foundation

struct SimulatorObservation {
    // MARK: - Property
    var implementations: [Implementation] {
        [
            .perform(describeUI),
            .perform(describeScreen),
            .perform(screenshot),
            .perform(recordVideo),
            .perform(recordLog),
            .perform(streamVideo),
            .perform(recordInput)
        ]
    }
    
    // Grid steps in points. A coarse grid only finds whether any remote content is on the
    // screen; a fine one collects it, an element at least this small apart from the
    // next.
    private static let remoteContentSearch = AccessibilityRemoteContentOptions(gridStepSize: 100)
    private static let remoteContentSweep = AccessibilityRemoteContentOptions(gridStepSize: 20)
    
    private let simulator: Simulator
    
    // MARK: - Initializer
    init(simulator: Simulator) {
        self.simulator = simulator
    }
    
    // MARK: - Public
    // MARK: - Private
    private func describeUI(_ operation: DescribeUIOperator) async throws -> [Element] {
        let reader = AccessibilityReader(simulator: simulator)
        let asked: AccessibilityElementQuery? =
            if let point = operation.point { try .element(at: point, on: try await Screen(of: simulator)) } else { nil }
        let frames = try await SpringBoard(simulator: simulator).frames()
        let found =
            if let asked {
                try await reader.read(asked)
            } else {
                try await reader.read(.frontmost, remoteContent: Self.remoteContentSearch)
            }
        let elements = operation.point == nil ? try await content(found, by: reader) : found
        
        return elements.map { element in Element(element, springBoardFrames: frames) }
    }
    
    /// The frontmost application with the content other processes draw inside it, as a
    /// web view's, each found where a press at a point lands and added after the
    /// application's own elements. SpringBoard's status bar is not the application's.
    private func content(
        _ found: [AccessibilityDocumentElement],
        by reader: AccessibilityReader
    ) async throws -> [AccessibilityDocumentElement] {
        guard found.contains(where: \.holdsRemoteContent) else { return found }
        
        let springBoard = try await SpringBoard(simulator: simulator).process()
        let content = found.map { element in element.removingRemoteContent(of: springBoard) }
        
        guard content.contains(where: \.holdsRemoteContent) else { return content }
        
        return try await reader.read(.frontmost, remoteContent: Self.remoteContentSweep)
            .map { element in element.removingRemoteContent(of: springBoard) }
    }
    
    private func describeScreen(_: DescribeScreenOperator) async throws -> Screen {
        try await Screen(of: simulator)
    }
    
    private func screenshot(_ operation: ScreenshotOperator) async throws -> Data {
        let configuration = ScreenshotConfiguration(encoding: ScreenshotEncoding(operation.format))
        
        return try await simulator.screenshot.take(configuration: configuration).imageData
    }
    
    private func recordVideo(_ operation: RecordVideoOperator) async throws -> Recording {
        try await whileBooted { _ in
            let file = VideoFile(path: operation.path)
            nonisolated(unsafe) let recording = try await simulator.videoRecording
                .start(toFile: operation.path)
            
            return Recording {
                // The stream is stopped before the file is finished, so a failure is the file's.
                do {
                    _ = try await recording.stop()
                } catch {
                    throw UnkeptRecording(reason: .recordingFailed(reason: "closing the recording: \(error)"))
                }
                
                try file.refuseUnwritten()
            }
        }
    }
    
    private func recordLog(_ operation: RecordLogOperator) async throws -> Recording {
        try await whileBooted { loss in
            try await LogStream(udid: simulator.udid)
                .start(to: operation.path, matching: operation.predicate, losing: loss)
        }
    }
    
    private func streamVideo(_ operation: StreamVideoOperator) async throws -> VideoStream {
        let configuration = VideoStreamConfiguration(
            format: VideoStreamFormat(operation.format),
            framesPerSecond: operation.framesPerSecond,
            rateControl: nil,
            scaleFactor: nil,
            keyFrameRate: nil
        )
        let outlet = Outlet(to: operation.sink)
        let recording = try await whileBooted { _ in
            let stream = try await simulator.videoStream.create(
                configuration: configuration,
                to: SynchronousDataConsumer { data in outlet.giveInTurn(data) }
            )
            
            // The stream stops once its encoder has given its last, which it cannot while it
            // waits for room.
            return Recording {
                outlet.end()
                try await stream.stopStreaming()
                try await outlet.close()
            }
        }
        
        return VideoStream(loss: { await recording.lost() }, end: { try await recording.stop() })
    }
    
    /// What is started, lost once the device is no longer booted: nothing in the
    /// framework tells a video or a stream that its device has gone.
    private func whileBooted(
        _ start: @escaping @Sendable (RecordingLoss) async throws -> Recording
    ) async throws -> Recording {
        let loss = RecordingLoss()
        let watching = Task { [simulator] in
            guard (try? await simulator.lifecycle.resolveLeavesState(.booted)) != nil else { return }
            
            loss.lose(.recordingFailed(reason: "the device ended the recording: it is no longer booted"))
        }
        let settle: @Sendable () -> Void = {
            watching.cancel()
            loss.end()
        }
        
        do {
            // A task of its own, as one cut short could leave the device recording.
            let recording = try await Task { try await start(loss) }.value
            
            return Recording(
                loss: { await loss.reason() },
                end: {
                    defer { settle() }
                    
                    try await recording.stop()
                }
            )
        } catch {
            settle()
            
            throw error
        }
    }
    
    /// The daemon records the process it is given and follows the screen from there, so
    /// the recording starts at whatever is in front, SpringBoard when no app is.
    private func recordInput(_ operation: RecordInputOperator) async throws -> InputRecording {
        let frontmost = try await AccessibilityReader(simulator: simulator).read(.frontmost)
        let found = frontmost.lazy.compactMap { element in element.pid ?? nil }.first
        let process = if let found { found } else { try await SpringBoard(simulator: simulator).process() }
        
        guard let process else {
            throw DigitError.recordingFailed(reason: "no process is in front to record")
        }
        
        // The sink may block, and the recording can end only on the queue its events come on.
        let outlet = Outlet(to: operation.sink)
        let recording = try await InputRecorder.start(on: simulator, process: Int32(process)) { event in
            outlet.give(event)
        }
        
        return InputRecording {
            await recording.lost()
        } end: {
            try await recording.stop()
            try await outlet.close()
        }
    }
}
