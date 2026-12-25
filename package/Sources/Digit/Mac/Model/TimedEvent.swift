//
//  TimedEvent.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

struct TimedEvent: Sendable, Equatable {
    // MARK: - Property
    // How long after the event before it.
    let wait: Duration
    let event: WindowEvent
    
    // MARK: - Initializer
    // MARK: - Public
    // MARK: - Private
}
