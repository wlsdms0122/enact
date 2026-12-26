//
//  StubVideoWriter.swift
//  DigitTests
//
//  Created by JSilver on 12/26/26.
//

import Foundation
@testable import Digit

struct StubVideoWriter: VideoWriter {
    // MARK: - Property
    let encoder: StubEncoder
    let sink: @Sendable (Data) -> Void
    
    // MARK: - Initializer
    // MARK: - Public
    func write(_ frame: VideoFrame) async throws -> Bool {
        if encoder.failing == encoder.log.count { throw DigitError.recordingFailed(reason: "the disk is full") }
        
        if let delay = encoder.delay { try await Task.sleep(for: delay) }
        
        guard encoder.leavingOut.remove(frame.picture.shade) == nil else {
            encoder.note("left out")
            
            return false
        }
        
        encoder.note("\(frame.picture.shade)@\(frame.tick)")
        sink(Data([frame.picture.shade]))
        
        return true
    }
    
    func close(at tick: Int) async throws {
        if let closing = encoder.closing { throw closing }
        
        encoder.note("closed@\(tick)")
    }
    
    func drop() async { encoder.note("dropped") }
    
    // MARK: - Private
}
