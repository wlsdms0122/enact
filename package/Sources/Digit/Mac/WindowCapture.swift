//
//  WindowCapture.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

// Takes the picture of one window alone, whatever covers it.
protocol WindowCapture: Sendable {
    func image(of window: Int, as format: ImageFormat) async throws -> Data
}
