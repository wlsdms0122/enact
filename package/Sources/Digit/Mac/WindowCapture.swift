//
//  WindowCapture.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

/// Takes the picture of one window alone, whatever covers it, and films it.
protocol WindowCapture: Sendable {
    func image(of window: Int, as format: ImageFormat) async throws -> Data
    
    /// Films it at the size `fit` gives for how large a picture of it is now.
    func film(_ window: Int, fitting fit: @Sendable (VideoSize) throws -> VideoSize) async throws -> any WindowFilm
}
