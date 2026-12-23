//
//  InstallKind.swift
//  Digit
//
//  Created by JSilver on 12/23/26.
//

import Foundation

public enum InstallKind: String, Sendable, Encodable {
    case user
    case userDevelopment = "user-development"
    case userEnterprise = "user-enterprise"
    case system
    case mac
    case unknown
}
