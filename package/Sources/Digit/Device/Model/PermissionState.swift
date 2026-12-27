//
//  PermissionState.swift
//  Digit
//
//  Created by JSilver on 12/27/26.
//

import Foundation

/// Whether a device allows this program one thing.
public struct PermissionState: Equatable, Encodable, Sendable {
    enum CodingKeys: String, CodingKey {
        case permission
        case isGranted = "granted"
    }
    
    // MARK: - Property
    public let permission: Permission
    public let isGranted: Bool
    
    // MARK: - Initializer
    // MARK: - Public
    // MARK: - Private
}
