//
//  VideoEncoder.swift
//  Digit
//
//  Created by JSilver on 12/26/26.
//

import Foundation

/// What encodes the videos of a Mac.
protocol VideoEncoder: Sendable {
    func encodes(_ size: VideoSize) -> Bool
    
    /// A file that is there is written over.
    func file(at path: String, of size: VideoSize) throws -> any VideoWriter
    
    func stream(
        as format: VideoFormat,
        of size: VideoSize,
        to sink: @escaping @Sendable (Data) -> Void
    ) throws -> any VideoWriter
}
