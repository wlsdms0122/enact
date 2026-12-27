//
//  OutputReader.swift
//  DigitCLI
//
//  Created by JSilver on 12/24/26.
//

import Foundation

/// Whoever reads what is written to a handle, the other end of a pipe or a socket. A file
/// has none that could go.
struct OutputReader: Sendable {
    // MARK: - Property
    private static let pollInterval: Duration = .milliseconds(200)
    
    private let handle: FileHandle
    
    /// Asked of writing alone: a socket whose other end has only stopped sending is hung up
    /// for reading, and is still read.
    private var isGone: Bool {
        var watched = pollfd(fd: handle.fileDescriptor, events: Int16(POLLOUT), revents: 0)
        
        return poll(&watched, 1, 0) > 0 && watched.revents & Int16(POLLHUP) != 0
    }
    
    // MARK: - Initializer
    init(of handle: FileHandle) {
        self.handle = handle
    }
    
    // MARK: - Public
    /// Waits for it to go, and is false where the task is cancelled first.
    func goes() async -> Bool {
        while !Task.isCancelled {
            if isGone { return true }
            
            try? await Task.sleep(for: Self.pollInterval)
        }
        
        return false
    }
    
    // MARK: - Private
}
