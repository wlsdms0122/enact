//
//  DeviceKind.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

public enum DeviceKind: String, Codable, Sendable {
    case simulator
    case mac
    
    // MARK: - Property
    var surface: Surface {
        switch self {
        case .simulator:
            .screen
        
        case .mac:
            .window
        }
    }
    
    // MARK: - Initializer
    // MARK: - Public
    // MARK: - Private
}
