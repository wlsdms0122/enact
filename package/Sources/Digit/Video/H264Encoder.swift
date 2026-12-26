//
//  H264Encoder.swift
//  Digit
//
//  Created by JSilver on 12/26/26.
//

import CoreMedia
import Foundation
import VideoToolbox

final class H264Encoder: FrameEncoder, @unchecked Sendable {
    // MARK: - Property
    private let session: VTCompressionSession
    // Every call to the session is made here, since any of them can block.
    private let queue = DispatchQueue(label: "digit.video.encoder")
    private let lock = NSLock()
    
    private var encoded: CMSampleBuffer?
    private var failure: OSStatus = noErr
    
    // MARK: - Initializer
    init(size: VideoSize) throws {
        var made: VTCompressionSession?
        let status = VTCompressionSessionCreate(
            allocator: nil,
            width: Int32(size.width),
            height: Int32(size.height),
            codecType: kCMVideoCodecType_H264,
            encoderSpecification: nil,
            imageBufferAttributes: nil,
            compressedDataAllocator: nil,
            outputCallback: nil,
            refcon: nil,
            compressionSessionOut: &made
        )
        
        guard status == noErr, let made else {
            throw DigitError.recordingFailed(
                reason: "macOS encodes no video of \(size.width) by \(size.height) pixels (\(status))"
            )
        }
        
        session = made
        
        // A stream has no place for a frame that is shown before one ahead of it.
        let needed: [CFString: Any] = [
            kVTCompressionPropertyKey_RealTime: true,
            kVTCompressionPropertyKey_AllowFrameReordering: false,
            kVTCompressionPropertyKey_MaxKeyFrameIntervalDuration: 10
        ]
        let setting = VTSessionSetProperties(made, propertyDictionary: needed as CFDictionary)
        
        guard setting == noErr else {
            VTCompressionSessionInvalidate(made)
            
            throw DigitError.recordingFailed(reason: "macOS does not encode a stream as it was asked to (\(setting))")
        }
        
        // Not every encoder takes it. `encode` has each frame out either way.
        _ = VTSessionSetProperty(made, key: kVTCompressionPropertyKey_MaxFrameDelayCount, value: 0 as CFNumber)
    }
    
    // MARK: - Public
    func encode(_ picture: Picture, at tick: Int) async throws -> CMSampleBuffer? {
        let time = CMTime(value: CMTimeValue(tick), timescale: CMTimeScale(VideoFrame.ticksPerSecond))
        let status = await onQueue { [self] in
            lock.withLock { (encoded, failure) = (nil, noErr) }
            
            let status = VTCompressionSessionEncodeFrame(
                session,
                imageBuffer: picture.pixels,
                presentationTimeStamp: time,
                duration: .invalid,
                frameProperties: nil,
                infoFlagsOut: nil
            ) { [weak self] status, flags, sample in
                self?.keep(flags.contains(.frameDropped) ? nil : sample, status)
            }
            
            guard status == noErr else { return status }
            
            // Every frame up to this one has been given out once it returns.
            return VTCompressionSessionCompleteFrames(session, untilPresentationTimeStamp: time)
        }
        
        let (sample, failure) = lock.withLock { (encoded, failure) }
        
        guard status == noErr, failure == noErr else {
            throw DigitError.recordingFailed(reason: "macOS did not encode a frame (\(status == noErr ? failure : status))")
        }
        
        return sample
    }
    
    func close() async {
        _ = await onQueue { [self] in
            let status = VTCompressionSessionCompleteFrames(session, untilPresentationTimeStamp: .invalid)
            
            VTCompressionSessionInvalidate(session)
            
            return status
        }
    }
    
    // MARK: - Private
    private func keep(_ sample: CMSampleBuffer?, _ status: OSStatus) {
        lock.withLock { (encoded, failure) = (sample, status) }
    }
    
    private func onQueue(_ work: @escaping @Sendable () -> OSStatus) async -> OSStatus {
        await withCheckedContinuation { continuation in
            queue.async { continuation.resume(returning: work()) }
        }
    }
}
