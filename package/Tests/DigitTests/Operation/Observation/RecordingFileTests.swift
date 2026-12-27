//
//  RecordingFileTests.swift
//  DigitTests
//
//  Created by JSilver on 12/24/26.
//

@testable import Digit
import Foundation
import Testing

@Suite("A recording is written to a file, in a folder that can be written in")
struct RecordingFileTests {
    // MARK: - Property
    private let directory: URL
    
    // MARK: - Initializer
    init() throws {
        directory = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
            .appendingPathComponent("digit-recording-file-test-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }
    
    // MARK: - Test
    @Test("a new file and one that is there are taken")
    func aFileIsTaken() throws {
        defer { try? FileManager.default.removeItem(at: directory) }
        
        // Given
        let there = directory.appendingPathComponent("there.mp4").path
        
        try Data("old".utf8).write(to: URL(fileURLWithPath: there))
        
        // When / Then
        #expect(try RecordingFile(there).path == there)
        #expect(try RecordingFile(directory.appendingPathComponent("new.mp4").path).path.hasSuffix("new.mp4"))
    }
    
    @Test("a folder, and a file in a folder that is not there, are refused as the argument's fault", arguments: ["", "/", "/none/new.mp4"])
    func aFolderIsRefused(_ name: String) {
        defer { try? FileManager.default.removeItem(at: directory) }
        
        // Given
        // When
        let refusal = #expect(throws: DigitError.self) { _ = try RecordingFile(directory.path + name) }
        
        // Then
        #expect(refusal?.refusesArgument == true)
    }
    
    @Test("a folder that cannot be written in is refused")
    func aLockedFolderIsRefused() throws {
        defer { try? FileManager.default.removeItem(at: directory) }
        
        // Given
        let locked = directory.appendingPathComponent("locked", isDirectory: true)
        
        try FileManager.default.createDirectory(at: locked, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o555])
        
        // When / Then
        #expect(throws: DigitError.self) { _ = try RecordingFile(locked.appendingPathComponent("new.mp4").path) }
    }
    
    // MARK: - Public
    // MARK: - Private
}
