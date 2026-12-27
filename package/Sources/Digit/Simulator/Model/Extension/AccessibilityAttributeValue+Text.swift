//
//  AccessibilityAttributeValue+Text.swift
//  Digit
//
//  Created by JSilver on 12/24/26.
//

import FBSimulatorAX
import Foundation

extension AccessibilityAttributeValue {
    /// What an element shows of itself as text: a number as it is written, a flag as 1 or 0,
    /// and none for a list or a number that is not finite.
    var text: String? {
        switch self {
        case let .string(text):
            text
        
        case let .bool(flag):
            NSNumber(value: flag).stringValue
        
        case let .int(number):
            NSNumber(value: number).stringValue
        
        case let .double(number):
            number.isFinite ? NSNumber(value: number).stringValue : nil
        
        case .array, .object, .null:
            nil
        
        @unknown default:
            nil
        }
    }
}
