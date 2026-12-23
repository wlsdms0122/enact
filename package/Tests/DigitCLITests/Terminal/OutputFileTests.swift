//
//  OutputFileTests.swift
//  DigitCLITests
//
//  Created by JSilver on 12/24/26.
//

import Foundation
import Testing
@testable import DigitCLI

@Suite("An output file is made or emptied as it is opened")
struct OutputFileTests {
    // MARK: - Property
    private let file = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
        .appendingPathComponent("digit-output-test-\(UUID().uuidString)")
    
    // MARK: - Initializer
    // MARK: - Test
    @Test("what was there stays until it is opened, and what is written after takes its place")
    func openingEmptiesIt() throws {
        defer { try? FileManager.default.removeItem(at: file) }
        
        // Given
        try Data("the older one".utf8).write(to: file)
        
        let sut = OutputFile(path: file.path)
        let before = try String(contentsOf: file, encoding: .utf8)
        
        // When
        try sut.open()
        try sut.write(Data("new".utf8))
        try sut.close()
        
        // Then
        #expect(before == "the older one")
        #expect(try String(contentsOf: file, encoding: .utf8) == "new")
    }
    
    @Test("a folder is refused")
    func aFolderIsRefused() {
        // Given
        let sut = OutputFile(path: NSTemporaryDirectory())
        
        // When / Then
        #expect(throws: (any Error).self) { try sut.open() }
    }
    
    // MARK: - Private
}
