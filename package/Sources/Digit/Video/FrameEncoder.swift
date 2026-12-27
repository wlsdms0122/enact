//
//  FrameEncoder.swift
//  Digit
//
//  Created by JSilver on 12/26/26.
//

import CoreMedia
import Foundation

/// Encodes pictures one at a time, each at a later tick than the one before.
protocol FrameEncoder: Sendable {
    /// The picture encoded, or nil where the encoder left it out. It holds none back.
    func encode(_ picture: Picture, at tick: Int) async throws -> CMSampleBuffer?
    
    /// macOS encodes nothing any more once this returns.
    func close() async
}
