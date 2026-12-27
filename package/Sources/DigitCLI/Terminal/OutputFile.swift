//
//  OutputFile.swift
//  DigitCLI
//
//  Created by JSilver on 12/24/26.
//

import ArgumentParser
import Digit
import Foundation

/// Where a command writes what comes while it runs: a file, or standard output where it is
/// given none. The file is made, or emptied, by the first write, or by the close where
/// there was none, so a recording that never began leaves what was there. Nothing is
/// written after a write that failed, and the close fails with what that one did.
final class OutputFile: @unchecked Sendable {
    // MARK: - Property
    private let path: String?
    private let standardOutput: FileHandle
    private let failures: AsyncStream<Void>
    private let failing: AsyncStream<Void>.Continuation
    
    // Nil until the file is made. Writes come one at a time, and the close after the last.
    private var handle: FileHandle?
    private var failure: DigitError?
    
    // MARK: - Initializer
    init(path: String?, standardOutput: FileHandle = .standardOutput) {
        let (failures, failing) = AsyncStream<Void>.makeStream()
        
        self.path = path
        self.standardOutput = standardOutput
        self.failures = failures
        self.failing = failing
    }
    
    // MARK: - Public
    /// Refuses a path nothing can be written to, and touches nothing there.
    func refuseUnwritable() throws {
        guard let path else { return }
        
        let file = URL(fileURLWithPath: path)
        let isThere = FileManager.default.fileExists(atPath: file.path)
        let written = isThere ? file : file.deletingLastPathComponent()
        var isFolder: ObjCBool = false
        
        // A file that is there is written over, and a new one is made in a folder.
        guard FileManager.default.fileExists(atPath: written.path, isDirectory: &isFolder),
            isFolder.boolValue != isThere,
            FileManager.default.isWritableFile(atPath: written.path)
        else {
            throw ValidationError("cannot write \(path)")
        }
    }
    
    func write(_ data: @autoclosure () throws -> Data) {
        guard failure == nil else { return }
        
        do {
            try opened().write(contentsOf: try data())
        } catch {
            let reason = (error as NSError).userInfo[NSUnderlyingErrorKey] ?? error
            
            failure = .recordingFailed(reason: "writing \(path ?? "standard output"): \(reason)")
            failing.yield()
        }
    }
    
    /// Waits until what is written reaches nobody: a write failed, or whoever reads it is
    /// gone. False where the task is cancelled first.
    func lost() async -> Bool {
        let reader = path == nil ? OutputReader(of: standardOutput) : nil
        
        return await withTaskGroup(of: Bool.self) { group in
            defer { group.cancelAll() }
            
            group.addTask { [failures] in await failures.first { _ in true } != nil }
            
            if let reader { group.addTask { await reader.goes() } }
            
            for await isLost in group where isLost { return true }
            
            return false
        }
    }
    
    func close() throws {
        guard let failure else { return try opened().close() }
        
        try? handle?.close()
        
        throw failure
    }
    
    // MARK: - Private
    private func opened() throws -> FileHandle {
        if let handle { return handle }
        
        let opened = try emptied()
        handle = opened
        
        return opened
    }
    
    private func emptied() throws -> FileHandle {
        guard let path else {
            // A reader that is gone fails the write rather than ending the process, which
            // still has the device to stop.
            _ = fcntl(standardOutput.fileDescriptor, F_SETNOSIGPIPE, 1)
            
            return standardOutput
        }
        
        let file = URL(fileURLWithPath: path)
        
        try Data().write(to: file)
        
        return try FileHandle(forWritingTo: file)
    }
}
