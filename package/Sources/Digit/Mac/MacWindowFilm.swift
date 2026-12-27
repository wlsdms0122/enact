//
//  MacWindowFilm.swift
//  Digit
//
//  Created by JSilver on 12/26/26.
//

import CoreMedia
import Foundation
@preconcurrency import ScreenCaptureKit

final class MacWindowFilm: NSObject, WindowFilm, @unchecked Sendable {
    // MARK: - Property
    /// How long macOS is given to stop the capture.
    private static let patience = 2.0
    
    let size: VideoSize
    
    private let filter: SCContentFilter
    private let configuration: SCStreamConfiguration
    private let queue = DispatchQueue(label: "digit.window.film")
    private let lock = NSLock()
    
    private var stream: SCStream?
    private var reading = FilmReading()
    
    // MARK: - Initializer
    init(size: VideoSize, filter: SCContentFilter, configuration: SCStreamConfiguration) {
        self.size = size
        self.filter = filter
        self.configuration = configuration
    }
    
    // MARK: - Public
    func picture() async throws -> Picture {
        let sample = try await SCScreenshotManager.captureSampleBuffer(
            contentFilter: filter,
            configuration: configuration
        )
        
        guard let pixels = CMSampleBufferGetImageBuffer(sample) else {
            throw DigitError.unreadableOutput(of: "the picture of the window", reason: "macOS gave none")
        }
        
        return Picture(pixels: pixels)
    }
    
    func begin() async throws {
        let stream = SCStream(filter: filter, configuration: configuration, delegate: self)
        
        try stream.addStreamOutput(self, type: .screen, sampleHandlerQueue: queue)
        
        // The form without a handler returns before the capture has started.
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, any Error>) in
            stream.startCapture { error in
                if let error { continuation.resume(throwing: error) } else { continuation.resume() }
            }
        }
        
        lock.withLock { self.stream = stream }
    }
    
    func read() -> FilmReading {
        lock.withLock {
            defer { reading.frame = nil }
            
            return reading
        }
    }
    
    func end() async {
        let stream = lock.withLock {
            defer { self.stream = nil }
            
            return self.stream
        }
        
        guard let stream else { return }
        
        // One that macOS has ended fails to stop, and has stopped. What was being handed over
        // when it stops has been once the queue comes to `done`.
        _ = await BoundedClose(seconds: Self.patience).run(
            closing: { [queue] done in stream.stopCapture { _ in queue.async(execute: done) } },
            givingUp: {}
        )
    }
    
    // MARK: - Private
}

extension MacWindowFilm: SCStreamOutput {
    func stream(_: SCStream, didOutputSampleBuffer sample: CMSampleBuffer, of _: SCStreamOutputType) {
        let attachments = CMSampleBufferGetSampleAttachmentsArray(sample, createIfNecessary: false)
            as? [[SCStreamFrameInfo: Any]]
        let status = (attachments?.first?[.status] as? Int).flatMap(SCFrameStatus.init(rawValue:))
        
        // Nothing is new, and the window can be seen.
        guard status != .idle else { return }
        
        let moment = CMSampleBufferGetPresentationTimeStamp(sample).seconds
        
        lock.withLock {
            guard let pixels = CMSampleBufferGetImageBuffer(sample), moment.isFinite else {
                reading.isSuspended = true
                
                return
            }
            
            reading.isSuspended = false
            reading.frame = Frame(picture: Picture(pixels: pixels), moment: moment...moment)
        }
    }
}

extension MacWindowFilm: SCStreamDelegate {
    func stream(_: SCStream, didStopWithError error: any Error) {
        let reason =
            switch (error as? SCStreamError)?.code {
            case .userStopped: "the person at the Mac stopped it"
            case .noCaptureSource: "the window is no longer there"
            default: error.localizedDescription
            }
        
        lock.withLock { reading.end = .recordingFailed(reason: "the device ended the recording: \(reason)") }
    }
}
