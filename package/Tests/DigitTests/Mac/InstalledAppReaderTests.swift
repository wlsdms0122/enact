//
//  InstalledAppReaderTests.swift
//  DigitTests
//
//  Created by JSilver on 12/25/26.
//

@testable import Digit
import Foundation
import Testing

@Suite("The applications of a Mac are those in its folders")
struct InstalledAppReaderTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("one is found at any depth, and none that is inside another or has no bundle id")
    func findsApplications() throws {
        // Given
        let folder = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
            .appendingPathComponent("digit-apps-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        
        try app("One.app", in: folder, ["CFBundleIdentifier": "com.one", "CFBundleName": "Uno"])
        try app("One.app/Contents/Inside.app", in: folder, ["CFBundleIdentifier": "com.inside"])
        try app("Tools/Deep/Two.app", in: folder, ["CFBundleIdentifier": "com.two"])
        try app("Nameless.app", in: folder, [:])
        try FileManager.default.createSymbolicLink(at: folder.appendingPathComponent("Loop"), withDestinationURL: folder)
        let sut = InstalledAppReader(folders: [folder, folder.appendingPathComponent("absent")])
        
        // When
        let apps = sut.apps()
        
        // Then
        #expect(apps.map(\.bundleID) == ["com.one", "com.two"])
        #expect(apps.map(\.name) == ["Uno", "Two"])
        #expect(apps.allSatisfy { app in app.installKind == .user && app.dataContainer == nil })
        #expect(apps.first?.bundlePath.hasSuffix("/One.app") == true)
    }
    
    @Test("one that stands under /System is the system's, by a link as well")
    func tellsTheSystemsOwn() throws {
        // Given
        let folder = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
            .appendingPathComponent("digit-apps-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        
        try app("Mine.app", in: folder, ["CFBundleIdentifier": "com.mine"])
        try FileManager.default.createSymbolicLink(
            at: folder.appendingPathComponent("Calculator.app"),
            withDestinationURL: URL(fileURLWithPath: "/System/Applications/Calculator.app")
        )
        let sut = InstalledAppReader(folders: [folder])
        
        // When
        let apps = sut.apps()
        
        // Then
        #expect(apps.map(\.bundleID) == ["com.apple.calculator", "com.mine"])
        #expect(apps.map(\.installKind) == [.system, .user])
    }
    
    // MARK: - Public
    // MARK: - Private
    private func app(_ path: String, in folder: URL, _ properties: [String: String]) throws {
        let contents = folder.appendingPathComponent(path).appendingPathComponent("Contents")
        
        try FileManager.default.createDirectory(at: contents, withIntermediateDirectories: true)
        try PropertyListSerialization.data(fromPropertyList: properties, format: .xml, options: 0)
            .write(to: contents.appendingPathComponent("Info.plist"))
    }
}
