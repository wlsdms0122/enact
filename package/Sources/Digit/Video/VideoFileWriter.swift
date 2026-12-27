//
//  VideoFileWriter.swift
//  Digit
//
//  Created by JSilver on 12/26/26.
//

@preconcurrency import AVFoundation
import Foundation

/// Writes a video to an MP4 file. AVAssetWriter raises on a call made out of turn, and its
/// status can change between a look and the call after it, so the calls are caught.
final class VideoFileWriter: VideoWriter, @unchecked Sendable {
    // MARK: - Property
    // How long macOS is given to take a frame, and to close the file.
    private static let patience = 30.0
    private static let call = RaisingCall()
    
    private let writer: AVAssetWriter
    private let input: AVAssetWriterInput
    private let adaptor: AVAssetWriterInputPixelBufferAdaptor
    private let opaque: OpaquePicture
    
    // MARK: - Initializer
    init(path: String, size: VideoSize) throws {
        let file = URL(fileURLWithPath: path)
        let settings: [String: Any] = [
            AVVideoCodecKey: AVVideoCodecType.h264,
            AVVideoWidthKey: size.width,
            AVVideoHeightKey: size.height,
            // A frame stands in the file where it is shown, and its time is the one it was given.
            AVVideoCompressionPropertiesKey: [AVVideoAllowFrameReorderingKey: false]
        ]
        
        opaque = try OpaquePicture(size: size)
        
        // AVAssetWriter writes over no file.
        if FileManager.default.fileExists(atPath: file.path) { try FileManager.default.removeItem(at: file) }
        
        writer = try AVAssetWriter(outputURL: file, fileType: .mp4)
        
        guard writer.canApply(outputSettings: settings, forMediaType: .video) else {
            throw DigitError.recordingFailed(reason: "macOS writes no video of \(size.width) by \(size.height) pixels")
        }
        
        input = AVAssetWriterInput(mediaType: .video, outputSettings: settings)
        input.expectsMediaDataInRealTime = true
        input.mediaTimeScale = CMTimeScale(VideoFrame.ticksPerSecond)
        adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input, sourcePixelBufferAttributes: nil)
        
        guard writer.canAdd(input) else {
            throw DigitError.recordingFailed(reason: "macOS writes no video of \(size.width) by \(size.height) pixels")
        }
        
        guard try Self.call.run({
            writer.add(input)
            
            return writer.startWriting()
        })
        else {
            throw failure("macOS did not start the file")
        }
        
        try Self.call.run { writer.startSession(atSourceTime: .zero) }
    }
    
    // MARK: - Public
    func write(_ frame: VideoFrame) async throws -> Bool {
        let deadline = ContinuousClock.now + .seconds(Self.patience)
        
        while writer.status == .writing, !input.isReadyForMoreMediaData {
            guard ContinuousClock.now < deadline else { throw failure("macOS takes no more frames") }
            
            try? await Task.sleep(for: .milliseconds(2))
        }
        
        let pixels = try opaque.make(from: frame.picture).pixels
        let time = time(of: frame.tick)
        
        guard writer.status == .writing,
            try Self.call.run({ adaptor.append(pixels, withPresentationTime: time) })
        else {
            throw failure("macOS did not take a frame")
        }
        
        return true
    }
    
    func close(at tick: Int) async throws {
        guard writer.status == .writing else { throw failure("macOS stopped writing the file") }
        
        let time = time(of: tick)
        
        try Self.call.run {
            writer.endSession(atSourceTime: time)
            input.markAsFinished()
        }
        
        let isDone = await BoundedClose(seconds: Self.patience).run(
            closing: { [self] done in
                // One that raised calls no handler.
                do {
                    try Self.call.run { writer.finishWriting(completionHandler: done) }
                } catch {
                    done()
                }
            },
            givingUp: { [self] in try? Self.call.run { writer.cancelWriting() } }
        )
        
        guard isDone, writer.status == .completed else { throw failure("macOS did not close the file") }
    }
    
    func drop() async {
        await withCheckedContinuation { continuation in
            // It blocks until macOS has let go of the frames.
            DispatchQueue.global().async { [self] in
                if writer.status == .writing { try? Self.call.run { writer.cancelWriting() } }
                
                continuation.resume()
            }
        }
    }
    
    // MARK: - Private
    private func time(of tick: Int) -> CMTime {
        CMTime(value: CMTimeValue(tick), timescale: CMTimeScale(VideoFrame.ticksPerSecond))
    }
    
    private func failure(_ what: String) -> DigitError {
        .recordingFailed(reason: writer.error.map { error in "\(what): \(error.localizedDescription)" } ?? what)
    }
}
