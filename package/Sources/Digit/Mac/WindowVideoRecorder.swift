//
//  WindowVideoRecorder.swift
//  Digit
//
//  Created by JSilver on 12/26/26.
//

import CoreMedia
import Foundation

/// Makes videos of windows. Each is made by a task of its own until it is stopped or the
/// device ends it, and either way the capture ends first and the writer after it.
struct WindowVideoRecorder: Sendable {
    // MARK: - Property
    private let server: any WindowServer
    private let capture: any WindowCapture
    private let encoder: any VideoEncoder
    private let clock: @Sendable () -> Double
    
    // MARK: - Initializer
    init(
        server: any WindowServer,
        capture: any WindowCapture,
        encoder: any VideoEncoder,
        clock: @escaping @Sendable () -> Double = { CMClockGetTime(CMClockGetHostTimeClock()).seconds }
    ) {
        self.server = server
        self.capture = capture
        self.encoder = encoder
        self.clock = clock
    }
    
    // MARK: - Public
    /// Starts the video of a window that was just found. Its first frame is written once this
    /// returns, and nothing was where this throws.
    func start(
        _ window: Int,
        framesPerSecond: Int? = nil,
        writing makeWriter: (any VideoEncoder, VideoSize) throws -> any VideoWriter
    ) async throws -> Recording {
        // A macOS that cannot say whether a window is there is told before anything starts.
        guard try server.isThere(window) else { throw DigitError.noSuchWindow(window) }
        
        let film = try await capture.film(window) { [encoder] size in
            guard let largest = size.largest(where: encoder.encodes) else {
                throw DigitError.recordingFailed(
                    reason: "macOS encodes no video of \(size.width) by \(size.height) pixels"
                )
            }
            
            return largest
        }
        let asked = clock()
        let first = Frame(picture: try await film.picture(), moment: asked...max(asked, clock()))
        
        guard !server.isLocked else { throw DigitError.locked }
        
        let video: WindowVideo
        
        do {
            try await film.begin()
            
            // A run stopped while it was starting has no video.
            try Task.checkCancellation()
            
            video = WindowVideo(
                of: window,
                from: film,
                to: try makeWriter(encoder, film.size),
                framesPerSecond: framesPerSecond,
                server: server,
                clock: clock,
                unlockedSince: asked
            )
        } catch {
            await film.end()
            
            throw error
        }
        
        do {
            try await video.write(first)
        } catch {
            await video.drop()
            
            throw error
        }
        
        return keep(video, pausing: Self.pause(at: framesPerSecond))
    }
    
    // MARK: - Private
    /// Twice as often as macOS gives a frame, or as one is due.
    private static func pause(at framesPerSecond: Int?) -> Duration {
        .milliseconds(max(1, min(8, 500 / (framesPerSecond ?? 60))))
    }
    
    private func keep(_ video: WindowVideo, pausing pause: Duration) -> Recording {
        let loss = RecordingLoss()
        // Cancelled by a stop. A step is a task of its own, which goes on to its end.
        let stepping = Task { () throws -> DigitError? in
            while !Task.isCancelled {
                if let ended = try await Task(operation: { try await video.step() }).value { return ended }
                
                try? await Task.sleep(for: pause)
            }
            
            return nil
        }
        let making = Task {
            defer { loss.end() }
            
            do {
                if let ended = try await stepping.value { loss.lose(ended) }
            } catch {
                loss.lose(Self.reason(of: error))
            }
            
            do {
                try await video.finish()
            } catch {
                loss.lose(Self.reason(of: error))
                
                throw Self.reason(of: error)
            }
        }
        
        return Recording(
            loss: { await loss.reason() },
            end: {
                stepping.cancel()
                try await making.value
            }
        )
    }
    
    private static func reason(of error: any Error) -> DigitError {
        error as? DigitError ?? .recordingFailed(reason: error.localizedDescription)
    }
}
