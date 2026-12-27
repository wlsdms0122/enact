//
//  VideoFrame.swift
//  Digit
//
//  Created by JSilver on 12/26/26.
//

import Foundation

/// A picture and where a video shows it, in ticks from the start of the video.
struct VideoFrame: Sendable {
    // MARK: - Property
    static let ticksPerSecond = 90_000
    
    let picture: Picture
    let tick: Int
    
    // MARK: - Initializer
    // MARK: - Public
    // MARK: - Private
}
