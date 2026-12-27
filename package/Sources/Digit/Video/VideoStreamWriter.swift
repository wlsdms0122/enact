//
//  VideoStreamWriter.swift
//  Digit
//
//  Created by JSilver on 12/26/26.
//

import FBControlCore
import FBVideoCore
import Foundation

/// Encodes a video and gives it out as it is encoded, in the form a stream of a simulator has.
/// The calls come one after another, so what is kept here is touched by one at a time.
final class VideoStreamWriter: VideoWriter, @unchecked Sendable {
    // MARK: - Property
    private let encoder: any FrameEncoder
    private let opaque: OpaquePicture
    private let writer: any EncodedFrameWriter
    private let outlet: Outlet<Data>
    private let logger = CompositeLogger(loggers: [])
    
    private var isClosed = false
    
    // MARK: - Initializer
    init(
        format: VideoFormat,
        size: VideoSize,
        encoder: any FrameEncoder,
        sink: @escaping @Sendable (Data) -> Void
    ) throws {
        self.opaque = try OpaquePicture(size: size)
        self.encoder = encoder
        self.writer = VideoStreamFormat(format).frameWriters().frameWriter
        self.outlet = Outlet(to: sink)
    }
    
    // MARK: - Public
    /// One is left out before it is encoded where too many wait to be taken. Left out after,
    /// it would be missing to the frames that are encoded against it.
    func write(_ frame: VideoFrame) async throws -> Bool {
        guard outlet.hasRoom,
            let sample = try await encoder.encode(try opaque.make(from: frame.picture), at: frame.tick)
        else {
            return false
        }
        
        nonisolated(unsafe) var bytes = Data()
        
        do {
            try writer.write(sample, to: SynchronousDataConsumer { data in bytes += data }, logger: logger)
        } catch {
            throw DigitError.recordingFailed(reason: "a frame could not be streamed: \(error)")
        }
        
        outlet.give(bytes)
        
        return true
    }
    
    func close(at _: Int) async throws {
        guard !isClosed else { return }
        
        isClosed = true
        await encoder.close()
        try await outlet.close()
    }
    
    func drop() async { try? await close(at: 0) }
    
    // MARK: - Private
}
