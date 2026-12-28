//
//  PackageVersionTool.swift
//  PackageVersionTool
//
//  Created by JSilver on 12/28/26.
//

import Foundation

/// Writes `packageVersion` from the `[package] version` of an open-package manifest, which
/// has to be a canonical `major.minor.patch`.
@main
struct PackageVersionTool {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Public
    static func main() {
        let arguments = Array(CommandLine.arguments.dropFirst())
        
        guard arguments.count == 2 else {
            fail("usage: PackageVersionTool <manifest.toml> <PackageVersion.swift>")
        }
        
        do {
            let manifest = try String(contentsOf: URL(filePath: arguments[0]), encoding: .utf8)
            
            guard let version = version(in: manifest) else {
                fail("\(arguments[0]) has no canonical [package] version")
            }
            
            let written = "let packageVersion = \"\(version)\"\n"
            try written.write(to: URL(filePath: arguments[1]), atomically: true, encoding: .utf8)
        } catch {
            fail("\(error)")
        }
    }
    
    // MARK: - Private
    private static func version(in manifest: String) -> String? {
        let table = manifest.split(separator: "\n")
            .drop { line in line != "[package]" }
            .dropFirst()
            .prefix { line in !line.hasPrefix("[") }
        let version = table.lazy.compactMap { line in
            line.wholeMatch(of: /version = "(\d+\.\d+\.\d+)"/)?.1
        }.first
        
        return version.map(String.init)
    }
    
    private static func fail(_ message: String) -> Never {
        FileHandle.standardError.write(Data("error: \(message)\n".utf8))
        exit(1)
    }
}
