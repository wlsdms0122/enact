//
//  PictureTests.swift
//  DigitTests
//
//  Created by JSilver on 12/26/26.
//

import CoreVideo
@testable import Digit
import Foundation
import Testing

@Suite("A picture is told from another by its pixels, and an encoder is given opaque ones")
struct PictureTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("two are the same where every pixel is")
    func comparesPixels() {
        // Given
        let sut = Picture.shaded(5)
        let other = Picture.shaded(5)
        let last = Picture.shaded(5)
        CVPixelBufferLockBaseAddress(last.pixels, [])
        let row = CVPixelBufferGetBytesPerRow(last.pixels)
        CVPixelBufferGetBaseAddress(last.pixels)!.storeBytes(of: 6, toByteOffset: row + 15, as: UInt8.self)
        CVPixelBufferUnlockBaseAddress(last.pixels, [])
        
        // When / Then
        #expect(sut.isSame(as: sut))
        #expect(sut.isSame(as: other))
        #expect(!sut.isSame(as: last))
        #expect(!sut.isSame(as: .shaded(5, width: 2)))
    }
    
    @Test("what is see-through is over black, and the picture itself stays as it was")
    func makesOpaque() throws {
        // Given
        let clear = Picture.shaded(0)
        let half = Picture.shaded(100)
        let sut = try OpaquePicture(size: VideoSize(width: 4, height: 2))
        
        // When
        let black = try sut.make(from: clear)
        let dark = try sut.make(from: half)
        
        // Then
        #expect(black.bytes == Array(repeating: [0, 0, 0, 255], count: 8).flatMap { pixel in pixel })
        #expect(dark.bytes == Array(repeating: [100, 100, 100, 255], count: 8).flatMap { pixel in pixel })
        #expect(CVPixelBufferGetPixelFormatType(black.pixels) == kCVPixelFormatType_32BGRA)
        #expect(half.bytes.allSatisfy { byte in byte == 100 })
    }
    
    @Test("no other format and no other size reaches an encoder", arguments: [
        Picture.shaded(1, format: kCVPixelFormatType_64RGBALE),
        Picture.shaded(1, format: kCVPixelFormatType_32ARGB),
        Picture.shaded(1, width: 8)
    ])
    func refusesOthers(_ picture: Picture) throws {
        // Given
        let sut = try OpaquePicture(size: VideoSize(width: 4, height: 2))
        
        // When / Then
        #expect(throws: DigitError.self) { try sut.make(from: picture) }
    }
    
    // MARK: - Public
    // MARK: - Private
}
