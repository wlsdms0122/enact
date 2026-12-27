//
//  WindowVideo.swift
//  Digit
//
//  Created by JSilver on 12/26/26.
//

import Foundation

/// The video of one window while it is made: what macOS gives of the window is put in its
/// place in the video and handed to the writer, a step at a time.
actor WindowVideo {
    // MARK: - Property
    private let window: Int
    private let film: any WindowFilm
    private let writer: any VideoWriter
    private let server: any WindowServer
    private let clock: @Sendable () -> Double
    
    private var timeline: VideoTimeline
    // Since when macOS has said the Mac is not locked, nil while it says it is.
    private var unlocked: Double?
    private var hasFailed = false
    // The picture asked for by itself, one at a time, and the last that came.
    private var asking: Task<Void, Never>?
    private var taken: Frame?
    
    // MARK: - Initializer
    /// The Mac was found unlocked by `moment`.
    init(
        of window: Int,
        from film: any WindowFilm,
        to writer: any VideoWriter,
        framesPerSecond: Int?,
        server: any WindowServer,
        clock: @escaping @Sendable () -> Double,
        unlockedSince moment: Double
    ) {
        self.window = window
        self.film = film
        self.writer = writer
        self.server = server
        self.clock = clock
        self.timeline = VideoTimeline(framesPerSecond: framesPerSecond)
        self.unlocked = moment
    }
    
    // MARK: - Public
    func write(_ frame: Frame) async throws {
        try await write(timeline.take(frame))
    }
    
    /// Writes what has come, and answers why the device ended the video once it has. What it
    /// throws is a failure to write.
    func step() async throws -> DigitError? {
        let reading = film.read()
        
        try await writeArrived(reading.frame)
        
        if let end = reading.end { return end }
        
        if reading.isSuspended {
            guard (try? server.isThere(window)) != false else {
                return .recordingFailed(reason: "the device ended the recording: window \(window) was closed")
            }
            
            if unlocked != nil { ask() }
        }
        
        try await write(timeline.pass(to: clock()))
        
        return nil
    }
    
    /// Stops the capture, writes what came until then, and closes what is written. A write that
    /// failed, now or before, keeps nothing from being closed. One that cannot be is given up.
    func finish() async throws {
        await film.end()
        asking?.cancel()
        
        let end = clock()
        var failure: (any Error)?
        
        if !hasFailed {
            do {
                try await writeArrived(film.read().frame)
                try await write(timeline.pass(to: end))
            } catch {
                failure = error
            }
        }
        
        do {
            try await writer.close(at: timeline.end(at: end))
        } catch {
            await writer.drop()
            
            throw failure ?? error
        }
        
        if let failure { throw failure }
    }
    
    func drop() async {
        await film.end()
        asking?.cancel()
        await writer.drop()
    }
    
    // MARK: - Private
    private func write(_ frames: [VideoFrame]) async throws {
        do {
            for frame in frames where try await !writer.write(frame) { timeline.leaveOut() }
        } catch {
            hasFailed = true
            
            throw error
        }
    }
    
    /// The lock is looked at after the frames have come, so each lies between the look that
    /// first found the Mac unlocked and this one.
    private func writeArrived(_ given: Frame?) async throws {
        let arrived = [given, taken].compactMap { frame in frame }
            .sorted { one, other in one.moment.lowerBound < other.moment.lowerBound }
        taken = nil
        
        guard !server.isLocked else {
            unlocked = nil
            
            return
        }
        
        let since = unlocked ?? clock()
        unlocked = since
        
        for frame in arrived where frame.moment.lowerBound >= since { try await write(frame) }
    }
    
    private func ask() {
        guard asking == nil else { return }
        
        let asked = clock()
        
        asking = Task {
            let picture = try? await film.picture()
            
            taken = picture.map { picture in Frame(picture: picture, moment: asked...max(asked, clock())) }
            asking = nil
        }
    }
}
