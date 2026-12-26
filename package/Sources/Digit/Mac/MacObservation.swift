//
//  MacObservation.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

struct MacObservation {
    // MARK: - Property
    var implementations: [Implementation] {
        [
            .perform(listWindows),
            .perform(describeUI),
            .perform(describeScreen),
            .perform(screenshot),
            .perform(recordVideo),
            .perform(streamVideo)
        ]
    }
    
    private let finder: WindowFinder
    private let capture: any WindowCapture
    private let recorder: WindowVideoRecorder
    
    // MARK: - Initializer
    init(finder: WindowFinder, capture: any WindowCapture, recorder: WindowVideoRecorder) {
        self.finder = finder
        self.capture = capture
        self.recorder = recorder
    }
    
    // MARK: - Public
    // MARK: - Private
    private func listWindows(_ operation: ListWindowsOperator) async throws -> [Window] {
        try finder.windows(of: operation.bundleID)
    }
    
    private func describeUI(_ operation: DescribeUIOperator) async throws -> [Element] {
        let window = try finder.window(named: operation)
        let elements = if let point = operation.point {
            try window.elements(at: point).suffix(1)
        } else {
            try window.elements()[...]
        }
        
        return elements.map { element in Element(element, in: window.frame) }
    }
    
    private func describeScreen(_ operation: DescribeScreenOperator) async throws -> Screen {
        try finder.window(named: operation).screen()
    }
    
    private func screenshot(_ operation: ScreenshotOperator) async throws -> Data {
        try await capture.image(of: finder.window(named: operation).number, as: operation.format)
    }
    
    private func recordVideo(_ operation: RecordVideoOperator) async throws -> Recording {
        try await recorder.start(finder.window(named: operation).number) { encoder, size in
            try encoder.file(at: operation.path, of: size)
        }
    }
    
    private func streamVideo(_ operation: StreamVideoOperator) async throws -> VideoStream {
        let recording = try await recorder.start(
            finder.window(named: operation).number,
            framesPerSecond: operation.framesPerSecond
        ) { encoder, size in
            try encoder.stream(as: operation.format, of: size, to: operation.sink)
        }
        
        return VideoStream(loss: { await recording.lost() }, end: { try await recording.stop() })
    }
}
