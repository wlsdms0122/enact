//
//  Permission+Mac.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import ApplicationServices
import CoreGraphics

extension Permission {
    /// Its name in the settings of the Mac, as macOS 27 has it and, in parentheses, as it
    /// was called before.
    var titleOnMac: String {
        switch self {
        case .control:
            "Device Control and Data Access (Accessibility)"
        
        case .capture:
            "Screen & System Audio Recording (Screen Recording)"
        }
    }
    
    /// Whether this program has it now. Neither call has macOS ask the person.
    var isGranted: Bool {
        switch self {
        case .control:
            AXIsProcessTrusted()
        
        case .capture:
            CGPreflightScreenCaptureAccess()
        }
    }
    
    /// Has macOS ask the person for it, and does not wait for the answer. Of two asked for at
    /// once the person can be shown one alone.
    func request() {
        switch self {
        case .control:
            // The value of `kAXTrustedCheckOptionPrompt`, a global that Swift 6 does not let be read.
            _ = AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary)
        
        case .capture:
            _ = CGRequestScreenCaptureAccess()
        }
    }
}
