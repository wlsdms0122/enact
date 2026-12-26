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
    // Whether it is of the input asked for, and not of what readies the window for it.
    let isAsked: Bool
    
    // MARK: - Initializer
    // MARK: - Public
    // MARK: - Private
}
