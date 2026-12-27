//
//  MacDeviceStage.swift
//  EnactWarpTests
//
//  Created by JSilver on 12/25/26.
//

@testable import Digit
@testable import EnactWarp
import Foundation
import Warp

/// A recording Mac behind a run, with an out dir of its own that goes away with it.
struct MacDeviceStage {
    // MARK: - Property
    let backend: RecordingMac
    let environment: EnactEnvironment
    
    private let directory: URL
    
    // MARK: - Initializer
    init(elements: [Element] = [], after earlier: [[Element]] = []) {
        let directory = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
            .appendingPathComponent("enact-test-\(UUID().uuidString)", isDirectory: true)
        let backend = RecordingMac(elements: elements, after: earlier)
        
        self.backend = backend
        self.directory = directory
        self.environment = EnactEnvironment(
            device: Device(backend: backend, lock: DeviceLock(directory: directory.appendingPathComponent("lock"))),
            outputDirectory: OutputDirectory(url: directory.appendingPathComponent("out"))
        )
    }
    
    // MARK: - Public
    /// Runs a scenario on this Mac and cleans up after it.
    func run(_ text: String) async throws -> Warp.Value {
        defer { try? FileManager.default.removeItem(at: directory) }
        
        return try await EnactWarpTests.run(text, environment: environment)
    }
    
    // MARK: - Private
}
