//
//  VideoSizeTests.swift
//  DigitTests
//
//  Created by JSilver on 12/26/26.
//

@testable import Digit
import Foundation
import Testing

@Suite("A video has even sides, and is no larger than what macOS encodes")
struct VideoSizeTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("an odd side is one less", arguments: [(641, 481, 640, 480), (640, 480, 640, 480), (1, 3, 2, 2)])
    func evens(_ width: Int, _ height: Int, _ evenWidth: Int, _ evenHeight: Int) {
        // Given
        // When
        let sut = VideoSize(width: width, height: height)
        
        // Then
        #expect(sut.width == evenWidth)
        #expect(sut.height == evenHeight)
    }
    
    @Test("one that is encoded is kept, and one that is not is the largest of its shape that is")
    func scalesDown() {
        // Given
        let wide = VideoSize(width: 6016, height: 3384)
        let tall = VideoSize(width: 1000, height: 8000)
        
        // When / Then
        #expect(wide.largest { _ in true } == wide)
        #expect(wide.largest { size in size.width <= 4096 && size.height <= 2304 } == VideoSize(width: 4096, height: 2304))
        #expect(tall.largest { size in size.height <= 4096 } == VideoSize(width: 512, height: 4096))
        #expect(wide.largest { _ in false } == nil)
    }
    
    // MARK: - Public
    // MARK: - Private
}
