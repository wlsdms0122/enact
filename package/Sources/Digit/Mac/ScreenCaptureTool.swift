//
//  ScreenCaptureTool.swift
//  Digit
//
//  Created by JSilver on 12/29/26.
//

import Foundation

/// Takes the picture of a window by the `screencapture` of macOS. Each run of it is answered
/// beside every other, where ScreenCaptureKit answers one process of a program at a time.
struct ScreenCaptureTool: Sendable {
    // MARK: - Property
    private let program: URL
    private let limit: TimeLimit
    
    // MARK: - Initializer
    init(program: URL = URL(fileURLWithPath: "/usr/sbin/screencapture"), within limit: Duration = .seconds(10)) {
        self.program = program
        self.limit = TimeLimit(limit, error: Self.unreadable("macOS did not give it within \(limit)"))
    }
    
    // MARK: - Public
    func picture(of window: Int, as format: ImageFormat) async throws -> Data {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("digit-\(UUID())", isDirectory: true)
        let file = folder.appendingPathComponent("window")
        let process = Process()
        let failure = Pipe()
        
        process.executableURL = program
        // Without a sound, a shadow or a resolution in the file.
        process.arguments = ["-x", "-o", "-r", "-t", type(of: format), "-l", "\(window)", file.path]
        process.standardInput = FileHandle.nullDevice
        process.standardOutput = FileHandle.nullDevice
        process.standardError = failure
        
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        
        // It ignores the signals that ask it to end where this process does.
        defer { if process.isRunning { kill(process.processIdentifier, SIGKILL) } }
        
        let (ends, end) = AsyncStream<Void>.makeStream()
        
        process.terminationHandler = { _ in end.finish() }
        try process.run()
        
        try await limit.wait { for await _ in ends {} }
        
        guard process.terminationStatus == 0, let picture = try? Data(contentsOf: file), !picture.isEmpty else {
            let said = String(decoding: failure.fileHandleForReading.availableData, as: UTF8.self)
                .trimmingCharacters(in: .whitespacesAndNewlines)
            
            throw Self.unreadable(said.isEmpty ? "macOS gave none" : said)
        }
        
        return picture
    }
    
    // MARK: - Private
    private func type(of format: ImageFormat) -> String {
        switch format {
        case .png: "png"
        case .jpeg: "jpg"
        }
    }
    
    private static func unreadable(_ reason: String) -> DigitError {
        .unreadableOutput(of: "the picture of the window", reason: reason)
    }
}
