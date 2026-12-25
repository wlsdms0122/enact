//
//  Permission.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

// What the person at a Mac has to permit before a program reaches other applications.
public enum Permission: String, Sendable, CaseIterable {
    case accessibility
    case screenRecording = "screen-recording"
    
    // MARK: - Property
    // Its name in the settings of the Mac.
    var title: String {
        switch self {
        case .accessibility:
            "Accessibility"
        
        case .screenRecording:
            "Screen Recording"
        }
    }
    
    // MARK: - Initializer
    // MARK: - Public
    // MARK: - Private
}
