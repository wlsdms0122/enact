//
//  SimulatorHIDError+Delivery.swift
//  Digit
//
//  Created by JSilver on 12/23/26.
//

import FBSimulatorControl

extension SimulatorHIDError {
    /// Whether the device takes no input of this kind, so nothing of it was sent.
    var isUnsupported: Bool {
        switch self {
        case .legacyInputSuppressed, .notImplementedOnDTUHIDTransport, .touchUnsupportedOnAppleTV:
            true
        
        default:
            false
        }
    }
    
    /// Whether the connection input went through is gone, and with it what was down.
    var isDisconnected: Bool {
        switch self {
        case .dtuhidConnectionInvalidated, .clientDisposed:
            true
        
        default:
            false
        }
    }
}
