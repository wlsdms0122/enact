//
//  InstallKind+Simulator.swift
//  Digit
//
//  Created by JSilver on 12/23/26.
//

import FBControlCore

extension InstallKind {
    init(_ type: ApplicationInstallType) {
        switch type {
        case .user:
            self = .user
        
        case .userDevelopment:
            self = .userDevelopment
        
        case .userEnterprise:
            self = .userEnterprise
        
        case .system:
            self = .system
        
        case .mac:
            self = .mac
        
        case .unknown:
            self = .unknown
        
        @unknown default:
            self = .unknown
        }
    }
}
