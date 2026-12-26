//
//  MacVideoEncoder.swift
//  Digit
//
//  Created by JSilver on 12/26/26.
//

import CoreMedia
import Foundation
import VideoToolbox

struct MacVideoEncoder: VideoEncoder {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Public
    func encodes(_ size: VideoSize) -> Bool {
        var session: VTCompressionSession?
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
            compressionSessionOut: &session
        )
        
        guard status == noErr, let session else { return false }
        
        VTCompressionSessionInvalidate(session)
        
        return true
    }
    
    func file(at path: String, of size: VideoSize) throws -> any VideoWriter {
        try VideoFileWriter(path: path, size: size)
    }
    
    func stream(
        as format: VideoFormat,
        of size: VideoSize,
        to sink: @escaping @Sendable (Data) -> Void
    ) throws -> any VideoWriter {
        try VideoStreamWriter(format: format, size: size, encoder: H264Encoder(size: size), sink: sink)
    }
    
    // MARK: - Private
}
