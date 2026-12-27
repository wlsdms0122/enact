//
//  StubFrameEncoder.swift
//  DigitTests
//
//  Created by JSilver on 12/26/26.
//

import CoreMedia
@testable import Digit
import Foundation

/// Gives samples in the shape of H.264 that hold the shade of the picture and no video.
final class StubFrameEncoder: FrameEncoder, @unchecked Sendable {
    // MARK: - Property
    var encoded: Int { lock.withLock { count } }
    var isClosed: Bool { lock.withLock { closed } }
    
    /// The shades that are left out, each once.
    var leavingOut: Set<UInt8> = []
    
    private let lock = NSLock()
    private var count = 0
    private var closed = false
    
    // MARK: - Initializer
    // MARK: - Public
    func encode(_ picture: Picture, at tick: Int) async throws -> CMSampleBuffer? {
        lock.withLock { count += 1 }
        
        guard leavingOut.remove(picture.shade) == nil else { return nil }
        
        return try Self.sample([0x65, picture.shade, 0xAB, 0xCD], at: tick)
    }
    
    func close() async { lock.withLock { closed = true } }
    
    // MARK: - Private
    private static func sample(_ unit: [UInt8], at tick: Int) throws -> CMSampleBuffer {
        let sequence: [UInt8] = [0x67, 0x42, 0x00, 0x0A, 0xF8, 0x41, 0xA2]
        let picture: [UInt8] = [0x68, 0xCE, 0x38, 0x80]
        var format: CMFormatDescription?
        
        sequence.withUnsafeBufferPointer { sequence in
            picture.withUnsafeBufferPointer { picture in
                _ = CMVideoFormatDescriptionCreateFromH264ParameterSets(
                    allocator: nil,
                    parameterSetCount: 2,
                    parameterSetPointers: [sequence.baseAddress!, picture.baseAddress!],
                    parameterSetSizes: [sequence.count, picture.count],
                    nalUnitHeaderLength: 4,
                    formatDescriptionOut: &format
                )
            }
        }
        
        let bytes = [0, 0, 0, UInt8(unit.count)] + unit
        let block = try CMBlockBuffer(length: bytes.count)
        try bytes.withUnsafeBytes { bytes in try block.replaceDataBytes(with: bytes) }
        
        return try CMSampleBuffer(
            dataBuffer: block,
            formatDescription: format!,
            numSamples: 1,
            sampleTimings: [
                CMSampleTimingInfo(
                    duration: .invalid,
                    presentationTimeStamp: CMTime(value: CMTimeValue(tick), timescale: CMTimeScale(VideoFrame.ticksPerSecond)),
                    decodeTimeStamp: .invalid
                )
            ],
            sampleSizes: [bytes.count]
        )
    }
}
