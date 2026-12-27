//
//  OpaquePicture.swift
//  Digit
//
//  Created by JSilver on 12/26/26.
//

import Accelerate
import CoreVideo
import Foundation

/// Makes the pictures an encoder is given: of 32BGRA, of one size, and over black. The colours
/// of a picture of a window are already multiplied by how opaque they are.
final class OpaquePicture: @unchecked Sendable {
    // MARK: - Property
    private let size: VideoSize
    private let pool: CVPixelBufferPool
    
    // MARK: - Initializer
    init(size: VideoSize) throws {
        let attributes: [CFString: Any] = [
            kCVPixelBufferPixelFormatTypeKey: kCVPixelFormatType_32BGRA,
            kCVPixelBufferWidthKey: size.width,
            kCVPixelBufferHeightKey: size.height,
            kCVPixelBufferIOSurfacePropertiesKey: [:] as CFDictionary
        ]
        var pool: CVPixelBufferPool?
        
        CVPixelBufferPoolCreate(nil, nil, attributes as CFDictionary, &pool)
        
        guard let pool else { throw DigitError.recordingFailed(reason: "macOS gave no memory for its frames") }
        
        self.size = size
        self.pool = pool
    }
    
    // MARK: - Public
    func make(from picture: Picture) throws -> Picture {
        let pixels = picture.pixels
        
        guard CVPixelBufferGetPixelFormatType(pixels) == kCVPixelFormatType_32BGRA,
            VideoSize(width: CVPixelBufferGetWidth(pixels), height: CVPixelBufferGetHeight(pixels)) == size
        else {
            throw DigitError.recordingFailed(reason: "macOS gave a frame of another size or format than it was asked for")
        }
        
        var made: CVPixelBuffer?
        
        CVPixelBufferPoolCreatePixelBuffer(nil, pool, &made)
        
        guard let made, copyOpaque(pixels, to: made) else {
            throw DigitError.recordingFailed(reason: "macOS gave no memory for a frame")
        }
        
        return Picture(pixels: made)
    }
    
    // MARK: - Private
    private func copyOpaque(_ source: CVPixelBuffer, to destination: CVPixelBuffer) -> Bool {
        guard CVPixelBufferLockBaseAddress(source, .readOnly) == kCVReturnSuccess else { return false }
        defer { CVPixelBufferUnlockBaseAddress(source, .readOnly) }
        
        guard CVPixelBufferLockBaseAddress(destination, []) == kCVReturnSuccess else { return false }
        defer { CVPixelBufferUnlockBaseAddress(destination, []) }
        
        var from = buffer(of: source)
        var into = buffer(of: destination)
        // The last of the four channels, which is the alpha of BGRA.
        let alpha: UInt8 = 0x1
        
        return vImageOverwriteChannelsWithScalar_ARGB8888(255, &from, &into, alpha, vImage_Flags(kvImageNoFlags))
            == kvImageNoError
    }
    
    private func buffer(of pixels: CVPixelBuffer) -> vImage_Buffer {
        vImage_Buffer(
            data: CVPixelBufferGetBaseAddress(pixels),
            height: vImagePixelCount(size.height),
            width: vImagePixelCount(size.width),
            rowBytes: CVPixelBufferGetBytesPerRow(pixels)
        )
    }
}
