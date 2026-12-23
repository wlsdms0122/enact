//
//  CommandTests.swift
//  EnactCLITests
//
//  Created by JSilver on 12/24/26.
//

import Foundation
import Testing
@testable import EnactCLI

@Suite("A command says how it ended by its status, and what it found on standard output")
struct CommandTests {
    // MARK: - Property
    private static let latin = Data([0x6E, 0x61, 0x6D, 0x65, 0x3A, 0x20, 0xE9])
    
    private let directory: URL
    private let sut = EnactCommand()
    
    // MARK: - Initializer
    init() throws {
        directory = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
            .appendingPathComponent("enact-command-\(UUID().uuidString)", isDirectory: true)
        
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try Self.latin.write(to: directory.appendingPathComponent("latin.yaml"))
    }
    
    // MARK: - Test
    @Test("a scenario that is there and is not UTF-8 is a run refused as load_failed, from a file and from standard input", arguments: ["latin.yaml", "-"])
    func aTextThatDoesNotReadIsReported(_ scenario: String) throws {
        defer { cleanUp() }
        
        // Given
        let named = scenario == "-" ? scenario : directory.appendingPathComponent(scenario).path
        
        // When
        let ended = try sut.run(["run", named, "--json"], input: Self.latin)
        
        // Then
        let report = try #require(try JSONSerialization.jsonObject(with: Data(ended.output.utf8)) as? [String: Any])
        
        #expect(ended.status == 1)
        #expect(report["refused"] as? String == "load_failed")
        #expect((report["detail"] as? String)?.hasPrefix("\(named): ") == true)
    }
    
    // MARK: - Private
    private func cleanUp() {
        try? FileManager.default.removeItem(at: directory)
    }
}
