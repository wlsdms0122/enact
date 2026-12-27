//
//  RunningProcess.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

struct RunningProcess: Sendable {
    // MARK: - Property
    let identifier: Int32
    /// Nil for one macOS did not launch as an application.
    let launched: Date?
    
    // MARK: - Initializer
    // MARK: - Public
    // MARK: - Private
}
