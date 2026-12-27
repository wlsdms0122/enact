//
//  ExistingFile.swift
//  Digit
//
//  Created by JSilver on 12/24/26.
//

import Foundation

/// A file or a bundle an operation reads, which is there.
struct ExistingFile {
    // MARK: - Property
    let path: String
    
    // MARK: - Initializer
    init(_ path: String) throws {
        guard FileManager.default.fileExists(atPath: path) else { throw DigitError.noSuchFile(path: path) }
        
        self.path = path
    }
    
    // MARK: - Public
    // MARK: - Private
}
