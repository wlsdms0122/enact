//
//  VideoFileTests.swift
//  DigitTests
//
//  Created by JSilver on 12/24/26.
//

@testable import Digit
import Foundation
import Testing

@Suite("Whether a video was written is read from its file")
struct VideoFileTests {
    // MARK: - Property
    private let file = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
        .appendingPathComponent("digit-video-file-test-\(UUID().uuidString).mp4")
    
    // MARK: - Initializer
    // MARK: - Test
    @Test("one that is not there, one that is empty and one that is as it was are none", arguments: [nil, "", "an older video"])
    func nothingWrittenIsRefused(_ before: String?) throws {
        defer { try? FileManager.default.removeItem(at: file) }
        
        // Given
        if let before { try Data(before.utf8).write(to: file) }
        
        let sut = VideoFile(path: file.path)
        
        // When / Then
        #expect(throws: UnkeptRecording.self) { try sut.refuseUnwritten() }
    }
    
    @Test("one written since is the video, over an older one or none", arguments: [nil, "", "an older video"])
    func writtenIsKept(_ before: String?) throws {
        defer { try? FileManager.default.removeItem(at: file) }
        
        // Given
        if let before {
            try Data(before.utf8).write(to: file)
            try FileManager.default.setAttributes([.modificationDate: Date(timeIntervalSinceNow: -60)], ofItemAtPath: file.path)
        }
        
        let sut = VideoFile(path: file.path)
        
        // When
        try Data("a newer video!".utf8).write(to: file)
        
        // Then
        #expect(throws: Never.self) { try sut.refuseUnwritten() }
    }
    
    // MARK: - Public
    // MARK: - Private
}
