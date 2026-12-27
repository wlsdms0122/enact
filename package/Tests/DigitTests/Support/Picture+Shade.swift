//
//  Picture+Shade.swift
//  DigitTests
//
//  Created by JSilver on 12/26/26.
//

import CoreVideo
@testable import Digit
import Foundation

extension Picture {
    /// Every byte of its pixels.
    var bytes: [UInt8] {
        CVPixelBufferLockBaseAddress(pixels, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(pixels, .readOnly) }
        
        let base = CVPixelBufferGetBaseAddress(pixels)!
        let row = CVPixelBufferGetBytesPerRow(pixels)
        
        return (0..<CVPixelBufferGetHeight(pixels)).flatMap { line in
            Array(UnsafeRawBufferPointer(start: base + line * row, count: CVPixelBufferGetWidth(pixels) * 4))
        }
    }
    
    var shade: UInt8 { bytes[0] }
    
    /// Pixels that all hold one value in every channel.
    static func shaded(
        _ shade: UInt8,
        width: Int = 4,
        height: Int = 2,
        format: OSType = kCVPixelFormatType_32BGRA
    ) -> Picture {
        var made: CVPixelBuffer?
        
        CVPixelBufferCreate(nil, width, height, format, nil, &made)
        
        let pixels = made!
        
        CVPixelBufferLockBaseAddress(pixels, [])
        defer { CVPixelBufferUnlockBaseAddress(pixels, []) }
        
        memset(CVPixelBufferGetBaseAddress(pixels)!, Int32(shade), CVPixelBufferGetBytesPerRow(pixels) * height)
        
        return Picture(pixels: pixels)
    }
}
