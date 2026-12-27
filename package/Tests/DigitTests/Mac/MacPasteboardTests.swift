//
//  MacPasteboardTests.swift
//  DigitTests
//
//  Created by JSilver on 12/25/26.
//

import AppKit
@testable import Digit
import Foundation
import Testing

@Suite("The pasteboard of a Mac holds the text it is given")
struct MacPasteboardTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("a text that is set is read back, and a pasteboard with none reads empty")
    func readsWhatWasSet() async throws {
        // Given
        // One of its own, not the one the person copies to.
        let pasteboard = NSPasteboard.withUniqueName()
        defer { pasteboard.releaseGlobally() }
        
        let sut = Device(backend: TableBackend(implementations: MacPasteboard(pasteboard).implementations))
        
        // When
        let empty = try await sut.run(ReadPasteboardOperator())
        try await sut.run(SetPasteboardOperator("a가\n"))
        
        // Then
        #expect(empty == "")
        #expect(try await sut.run(ReadPasteboardOperator()) == "a가\n")
    }
    
    // MARK: - Public
    // MARK: - Private
}
