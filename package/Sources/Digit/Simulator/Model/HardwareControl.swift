//
//  HardwareControl.swift
//  Digit
//
//  Created by JSilver on 12/23/26.
//

import FBSimulatorControl

/// A thing on the device a hand presses: a key of the hardware keyboard or a button.
enum HardwareControl: Hashable {
    case key(UInt32)
    case button(Button)
    
    // MARK: - Property
    var name: String {
        switch self {
        case let .key(code):
            "the key \(KeyboardLayout().name(of: code))"
        
        case let .button(button):
            "the button \(button.rawValue)"
        }
    }
    
    var isKey: Bool {
        if case .key = self { true } else { false }
    }
    
    // MARK: - Initializer
    // MARK: - Public
    func event(_ direction: SimulatorHIDDirection) -> SimulatorHIDEvent {
        switch self {
        case let .key(code):
            .keyboard(direction: direction, keyCode: code)
        
        case let .button(button):
            .button(direction: direction, button: SimulatorHIDButton(button))
        }
    }
    
    // MARK: - Private
}
