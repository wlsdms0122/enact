//
//  Permission+Mac.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import ApplicationServices
import CoreGraphics

extension Permission {
    // Whether this program has it now. Neither call has macOS ask the person.
    var isGranted: Bool {
        switch self {
        case .accessibility:
            AXIsProcessTrusted()
        
        case .screenRecording:
            CGPreflightScreenCaptureAccess()
        }
    }
}
