//
//  StreamVideo.swift
//  DigitCLI
//
//  Created by JSilver on 11/10/26.
//

import ArgumentParser
import Digit
import Foundation

struct StreamVideo: AsyncParsableCommand {
    // MARK: - Property
    static let configuration = CommandConfiguration(
        commandName: Operation.streamVideo.rawValue,
        abstract: "Stream the screen until this command is stopped.",
        discussion: """
            Writes the video to standard output, or to --output, and runs until \
            interrupted (Ctrl-C, or SIGTERM from whoever started it), or fails \
            once the device ends it, as one shut down does, a write fails, or \
            whoever reads standard output is gone. h264 is an \
            Annex B elementary stream, which players and ffmpeg read as it is \
            (| ffplay -f h264 -). fmp4 is the same video in fragmented MP4, the \
            form a browser's Media Source Extensions take. A frame is sent each \
            time the screen changes, so a still screen sends none; --fps sends \
            that many a second instead. To act on the device while watching it, \
            run a session beside the stream.
            """
    )
    
    @OptionGroup var target: DeviceOption
    @Option(help: "h264 or fmp4") var format: VideoFormat = .h264
    @Option(help: "frames a second, instead of a frame each time the screen changes") var fps: Int?
    @Option(help: "file to write, instead of standard output") var output: String?
    
    // MARK: - Initializer
    // MARK: - Public
    func validate() throws {
        guard output != nil || isatty(STDOUT_FILENO) == 0 else {
            throw ValidationError("standard output is a terminal. Pipe it to a player or pass --output")
        }
    }
    
    func run() async throws {
        let destination = OutputFile(path: output)
        let streaming = try StreamVideoOperator(format: format, framesPerSecond: fps) { data in
            destination.write(data)
        }
        let device = try target.device()
        let signals = SignalWaiter([SIGINT, SIGTERM])
        defer { signals.disarm() }
        
        try destination.refuseUnwritable()
        
        let stream = try await device.run(streaming)
        let recording = LiveRecording(
            lost: { await stream.lost() },
            stop: { try await stream.stop() },
            to: destination
        )
        
        try await recording.keep { await signals.wait() }
    }
    
    // MARK: - Private
}
