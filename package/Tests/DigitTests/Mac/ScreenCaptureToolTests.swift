//
//  ScreenCaptureToolTests.swift
//  DigitTests
//
//  Created by JSilver on 12/29/26.
//

@testable import Digit
import Foundation
import Testing

@Suite("The picture of a window is what the capture tool writes, and none is waited for without end")
struct ScreenCaptureToolTests {
    // MARK: - Property
    private let folder = FileManager.default.temporaryDirectory.appendingPathComponent("digit-tool-test-\(UUID())")
    
    // MARK: - Initializer
    init() throws {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    }
    
    // MARK: - Test
    @Test("it is asked for the window alone, in the format, and its file is the picture", arguments: [
        (ImageFormat.png, "-x -o -r -t png -l 7"),
        (.jpeg, "-x -o -r -t jpg -l 7")
    ])
    func givesWhatIsWritten(_ format: ImageFormat, _ asked: String) async throws {
        // Given
        let sut = ScreenCaptureTool(program: try program(#"for file; do :; done; printf %s "${*% *}" > "$file""#))
        
        // When
        let picture = try await sut.picture(of: 7, as: format)
        
        // Then
        #expect(String(decoding: picture, as: UTF8.self).hasPrefix(asked))
    }
    
    @Test("one that fails or writes nothing is refused, in its own words where it has any", arguments: [
        ("echo 'no image of it' >&2; exit 1", "no image of it"),
        ("exit 1", "macOS gave none"),
        ("exit 0", "macOS gave none")
    ])
    func refusesNone(_ script: String, _ reason: String) async throws {
        // Given
        let sut = ScreenCaptureTool(program: try program(script))
        
        // When
        let error = await #expect(throws: DigitError.self) { try await sut.picture(of: 7, as: .png) }
        
        // Then
        #expect(try #require(error).description.hasSuffix(reason))
    }
    
    @Test("one that never ends is ended once its time is up or the wait is cancelled", arguments: [true, false])
    func endsWhatNeverEnds(_ isCancelled: Bool) async throws {
        // Given
        let note = folder.appendingPathComponent("process")
        let sut = ScreenCaptureTool(
            program: try program("trap '' TERM INT; echo $$ > '\(note.path).part'; mv '\(note.path).part' '\(note.path)'; exec sleep 600"),
            within: isCancelled ? .seconds(600) : .seconds(1)
        )
        
        // When
        let taking = Task { try await sut.picture(of: 7, as: .png) }
        
        while !FileManager.default.fileExists(atPath: note.path) { try await Task.sleep(for: .milliseconds(5)) }
        
        if isCancelled { taking.cancel() }
        
        let outcome = await taking.result
        
        // Then
        let process = try #require(Int32(String(contentsOf: note, encoding: .utf8).trimmingCharacters(in: .whitespacesAndNewlines)))
        
        #expect(throws: (any Error).self) { try outcome.get() }
        
        while kill(process, 0) == 0 { try await Task.sleep(for: .milliseconds(5)) }
    }
    
    // MARK: - Public
    // MARK: - Private
    private func program(_ script: String) throws -> URL {
        let file = folder.appendingPathComponent("tool-\(UUID())")
        
        try "#!/bin/sh\n\(script)\n".write(to: file, atomically: true, encoding: .utf8)
        try FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: file.path)
        
        return file
    }
}
