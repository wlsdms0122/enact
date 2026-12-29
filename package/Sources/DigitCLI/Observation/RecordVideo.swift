//
//  RecordVideo.swift
//  DigitCLI
//
//  Created by JSilver on 8/16/26.
//

import ArgumentParser
import Digit
import Foundation

struct RecordVideo: AsyncParsableCommand {
    // MARK: - Property
    static let configuration = CommandConfiguration(
        commandName: Operation.recordVideo.rawValue,
        abstract: "Record the screen, or one window of a Mac, until this command is stopped.",
        discussion: """
            Runs until interrupted (Ctrl-C, SIGTERM or SIGHUP from whoever started it) \
            and closes the file before exiting, or fails once the device ends \
            the recording, as one shut down does. How long to record is the \
            caller's decision, so this process staying alive is the handle for \
            it. The recording belongs to this connection and no separate run \
            can reach it. The video of a window has the size the window had at \
            first, goes on while the window is covered, minimized or on another \
            Space, holds its last frame while the Mac is locked, and fails once \
            the window is closed, with what was recorded kept. One process at a \
            time records or streams windows of a Mac, from its first video until \
            it exits, and any other is refused. Never end this \
            command with SIGKILL, which can leave the video encoder of macOS at work.
            """
    )
    
    @OptionGroup var target: DeviceOption
    @Option(help: "number of the window, on a Mac") var window: Int?
    @Option(help: "file to write") var output: String
    
    // MARK: - Initializer
    // MARK: - Public
    func run() async throws {
        try await target.becomeResponsible()
        
        let device = try target.device()
        let recorded = try await device.recordVideo(of: window, to: output, stoppingWhenLost: true) {
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 100_000_000)
            }
        }
        
        if let lost = recorded.lost { throw lost }
        
        try recorded.outcome.get()
    }
    
    // MARK: - Private
}
