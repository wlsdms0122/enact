//
//  EventPoster.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

/// Hands an event to the application of one window and to nothing else of the Mac.
protocol EventPoster: Sendable {
    /// Throws where macOS lacks a function an event needs, before any is sent.
    func prepare() throws
    
    /// Comes back once macOS has taken the event, so that the process may end right after.
    func post(_ event: WindowEvent, to target: WindowTarget) throws
}
