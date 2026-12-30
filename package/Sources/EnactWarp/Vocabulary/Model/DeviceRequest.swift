//
//  DeviceRequest.swift
//  EnactWarp
//
//  Created by JSilver on 12/25/26.
//

import Digit
import Foundation

/// What a verb asks a device for: an operation, and what it has it done to.
package struct DeviceRequest: Sendable, Hashable {
    // MARK: - Property
    package let operation: Digit.Operation
    /// Nil where it is asked for in the form of the device it runs on.
    package let surface: Surface?
    
    // MARK: - Initializer
    package init(_ operation: Digit.Operation, on surface: Surface?) {
        self.operation = operation
        self.surface = surface
    }
    
    // MARK: - Public
    // MARK: - Private
}
