//
//  SessionReply.swift
//  DigitCLI
//
//  Created by JSilver on 11/10/26.
//

import Foundation

package enum SessionReply: Encodable, Sendable {
    case result(any Encodable & Sendable)
    case error(SessionFailure)
    
    private enum CodingKeys: String, CodingKey {
        case result
        case error
    }
    
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Public
    package func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        switch self {
        case let .result(value):
            try container.encode(value, forKey: .result)
        case let .error(failure):
            try container.encode(failure, forKey: .error)
        }
    }
    
    /// Written straight to the descriptor as one line, since whoever reads a
    /// line is waiting for it and a buffered print would hold it back. A reader
    /// that is gone fails the write rather than ending the process, which may
    /// still have to let go of what the session holds.
    package func write() throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        
        let line = try encoder.encode(self) + Data("\n".utf8)
        
        _ = fcntl(STDOUT_FILENO, F_SETNOSIGPIPE, 1)
        
        do {
            try FileHandle.standardOutput.write(contentsOf: line)
        } catch {
            throw UnansweredLine(reason: "\((error as NSError).userInfo[NSUnderlyingErrorKey] ?? error)")
        }
    }
    
    // MARK: - Private
}
