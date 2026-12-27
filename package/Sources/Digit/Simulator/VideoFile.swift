//
//  VideoFile.swift
//  Digit
//
//  Created by JSilver on 12/24/26.
//

import Foundation

/// The file a video is written to, seen before the recorder starts. The recorder opens it
/// at its first frame and tells nobody where it could not, so whether it wrote one is read
/// from the file.
struct VideoFile {
    private struct State: Equatable {
        let size: Int
        let modified: Date
    }
    
    // MARK: - Property
    private let path: String
    private let before: State?
    
    // MARK: - Initializer
    init(path: String) {
        self.path = path
        self.before = Self.state(of: path)
    }
    
    // MARK: - Public
    func refuseUnwritten() throws {
        guard let now = Self.state(of: path), now.size > 0, now != before else {
            throw UnkeptRecording(reason: .recordingFailed(reason: "no video was written to \(path)"))
        }
    }
    
    // MARK: - Private
    private static func state(of path: String) -> State? {
        guard let attributes = try? FileManager.default.attributesOfItem(atPath: path),
            let size = attributes[.size] as? Int,
            let modified = attributes[.modificationDate] as? Date
        else {
            return nil
        }
        
        return State(size: size, modified: modified)
    }
}
