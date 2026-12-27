//
//  VideoWriter.swift
//  Digit
//
//  Created by JSilver on 12/26/26.
//

import Foundation

/// Encodes the frames of one video and writes them. The calls come one after another, and
/// each returns, or throws, once macOS is done with what it was given or holds it.
protocol VideoWriter: Sendable {
    /// Whether the frame is in the video. One that is not was left out, and nothing is wrong.
    func write(_ frame: VideoFrame) async throws -> Bool
    
    /// Encodes what is still to be, and closes what is written, the last frame shown until the
    /// tick. It may come after a write that failed, and keeps what was written before. macOS encodes nothing of it any more once this returns or throws.
    func close(at tick: Int) async throws
    
    /// Gives up what is written where it is not closed. macOS encodes nothing of it any more once this returns.
    func drop() async
}
