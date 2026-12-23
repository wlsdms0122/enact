//
//  OutputFile.swift
//  DigitCLI
//
//  Created by JSilver on 12/24/26.
//

import ArgumentParser
import Foundation

// Where a command writes what comes while it runs: a file, or standard output where it is
// given none. The file is made, or emptied, as it is opened and not before.
final class OutputFile: @unchecked Sendable {
    // MARK: - Property
    private let path: String?
    
    // Set before anything is written.
    private var handle = FileHandle.standardOutput
    
    // MARK: - Initializer
    init(path: String?) {
        self.path = path
    }
    
    // MARK: - Public
    func open() throws {
        guard let path else { return }
        
        guard FileManager.default.createFile(atPath: path, contents: nil), let opened = FileHandle(forWritingAtPath: path) else {
            throw ValidationError("cannot write \(path)")
        }
        
        handle = opened
    }
    
    func write(_ data: Data) throws {
        try handle.write(contentsOf: data)
    }
    
    func close() throws {
        try handle.close()
    }
    
    // MARK: - Private
}
