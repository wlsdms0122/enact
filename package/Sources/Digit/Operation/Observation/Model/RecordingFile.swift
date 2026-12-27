//
//  RecordingFile.swift
//  Digit
//
//  Created by JSilver on 12/24/26.
//

import Foundation

/// A file a recording can be written to: no folder, and in a folder that can be
/// written in. One that is there already is written over.
struct RecordingFile {
    // MARK: - Property
    let path: String
    
    // MARK: - Initializer
    init(_ path: String) throws {
        let file = URL(fileURLWithPath: path)
        let folder = file.deletingLastPathComponent().path
        
        guard !Self.isFolder(file.path) else {
            throw DigitError.unwritable(path: path, reason: "it is a folder")
        }
        
        guard Self.isFolder(folder), FileManager.default.isWritableFile(atPath: folder) else {
            throw DigitError.unwritable(path: path, reason: "\(folder) is no folder that can be written in")
        }
        
        self.path = path
    }
    
    // MARK: - Public
    // MARK: - Private
    private static func isFolder(_ path: String) -> Bool {
        var isFolder: ObjCBool = false
        
        return FileManager.default.fileExists(atPath: path, isDirectory: &isFolder) && isFolder.boolValue
    }
}
