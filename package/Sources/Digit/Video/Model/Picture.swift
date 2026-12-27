//
//  Picture.swift
//  Digit
//
//  Created by JSilver on 12/26/26.
//

import CoreVideo
import Foundation

/// Pixels that nothing writes to once they are a picture.
struct Picture: @unchecked Sendable {
    // MARK: - Property
    let pixels: CVPixelBuffer
    
    // MARK: - Initializer
    // MARK: - Public
    /// Whether every pixel is alike. What a row holds past its pixels is not looked at.
    func isSame(as other: Picture) -> Bool {
        guard pixels !== other.pixels else { return true }
        
        let width = CVPixelBufferGetWidth(pixels)
        let height = CVPixelBufferGetHeight(pixels)
        
        guard width == CVPixelBufferGetWidth(other.pixels), height == CVPixelBufferGetHeight(other.pixels),
            CVPixelBufferLockBaseAddress(pixels, .readOnly) == kCVReturnSuccess
        else {
            return false
        }
        
        defer { CVPixelBufferUnlockBaseAddress(pixels, .readOnly) }
        
        guard CVPixelBufferLockBaseAddress(other.pixels, .readOnly) == kCVReturnSuccess else { return false }
        defer { CVPixelBufferUnlockBaseAddress(other.pixels, .readOnly) }
        
        guard let own = CVPixelBufferGetBaseAddress(pixels), let others = CVPixelBufferGetBaseAddress(other.pixels) else {
            return false
        }
        
        let ownRow = CVPixelBufferGetBytesPerRow(pixels)
        let othersRow = CVPixelBufferGetBytesPerRow(other.pixels)
        
        return (0..<height).allSatisfy { line in
            memcmp(own + line * ownRow, others + line * othersRow, width * 4) == 0
        }
    }
    
    // MARK: - Private
}
