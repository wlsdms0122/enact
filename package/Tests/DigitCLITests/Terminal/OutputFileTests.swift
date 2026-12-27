//
//  OutputFileTests.swift
//  DigitCLITests
//
//  Created by JSilver on 12/24/26.
//

import ArgumentParser
import Digit
@testable import DigitCLI
import Foundation
import Testing

@Suite("An output file is made or emptied by what is first written to it")
struct OutputFileTests {
    // MARK: - Property
    private let file = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
        .appendingPathComponent("digit-output-test-\(UUID().uuidString)")
    
    // MARK: - Initializer
    // MARK: - Test
    @Test("what was there stays until something is written, which takes its place")
    func theFirstWriteEmptiesIt() throws {
        defer { try? FileManager.default.removeItem(at: file) }
        
        // Given
        try Data("the older one".utf8).write(to: file)
        
        let sut = OutputFile(path: file.path)
        
        // When
        try sut.refuseUnwritable()
        
        let before = try String(contentsOf: file, encoding: .utf8)
        
        sut.write(Data("new".utf8))
        sut.write(Data("er".utf8))
        try sut.close()
        
        // Then
        #expect(before == "the older one")
        #expect(try String(contentsOf: file, encoding: .utf8) == "newer")
    }
    
    @Test("one closed with nothing written is empty, whatever was there", arguments: [true, false])
    func closingEmptiesIt(_ isThere: Bool) throws {
        defer { try? FileManager.default.removeItem(at: file) }
        
        // Given
        if isThere { try Data("the older one".utf8).write(to: file) }
        
        let sut = OutputFile(path: file.path)
        
        // When
        try sut.refuseUnwritable()
        
        let wasThere = FileManager.default.fileExists(atPath: file.path)
        
        try sut.close()
        
        // Then
        #expect(wasThere == isThere)
        #expect(try Data(contentsOf: file).isEmpty)
    }
    
    @Test("a folder, and a file in a folder that is not there, are refused", arguments: ["", "none/new"])
    func aFolderIsRefused(_ name: String) {
        // Given
        let sut = OutputFile(path: NSTemporaryDirectory() + name)
        
        // When / Then
        #expect(throws: ValidationError.self) { try sut.refuseUnwritable() }
    }
    
    @Test("a new file under one that is no folder is refused")
    func aFileUnderAFileIsRefused() throws {
        defer { try? FileManager.default.removeItem(at: file) }
        
        // Given
        try Data("no folder".utf8).write(to: file)
        
        let sut = OutputFile(path: file.path + "/new")
        
        // When / Then
        #expect(throws: ValidationError.self) { try sut.refuseUnwritable() }
    }
    
    @Test("a file that cannot be written is refused and left as it was")
    func aLockedFileIsRefused() throws {
        defer { try? FileManager.default.removeItem(at: file) }
        
        // Given
        try Data("locked".utf8).write(to: file)
        try FileManager.default.setAttributes([.posixPermissions: 0o444], ofItemAtPath: file.path)
        
        let sut = OutputFile(path: file.path)
        
        // When / Then
        #expect(throws: ValidationError.self) { try sut.refuseUnwritable() }
        #expect(try String(contentsOf: file, encoding: .utf8) == "locked")
    }
    
    @Test("a write whose reader is gone fails the close, and does not end the process")
    func aWriteNobodyReadsFailsTheClose() throws {
        // Given
        let pipe = Pipe()
        let sut = OutputFile(path: nil, standardOutput: pipe.fileHandleForWriting)
        
        try pipe.fileHandleForReading.close()
        
        // When
        sut.write(Data("a frame".utf8))
        
        // Then
        #expect(throws: DigitError.self) { try sut.close() }
    }
    
    @Test("a write that failed is told, and nothing is written after it")
    func nothingFollowsAFailedWrite() async throws {
        defer { try? FileManager.default.removeItem(at: file) }
        
        // Given
        let written = file.appendingPathComponent("new")
        let sut = OutputFile(path: written.path)
        
        // When
        sut.write(Data("a frame".utf8))
        
        let isLost = await sut.lost()
        
        try FileManager.default.createDirectory(at: file, withIntermediateDirectories: true)
        sut.write(Data("the next".utf8))
        
        // Then
        #expect(isLost)
        #expect(throws: DigitError.self) { try sut.close() }
        #expect(!FileManager.default.fileExists(atPath: written.path))
    }
    
    @Test("one still written to is not lost when nobody waits for it any more", .timeLimit(.minutes(1)))
    func aCancelledWaitIsNoLoss() async {
        // Given
        let pipe = Pipe()
        let suts = [OutputFile(path: file.path), OutputFile(path: nil, standardOutput: pipe.fileHandleForWriting)]
        
        for sut in suts {
            // When
            let waiting = Task { await sut.lost() }
            
            waiting.cancel()
            
            // Then
            #expect(await !waiting.value)
        }
    }
    
    // MARK: - Public
    // MARK: - Private
}
