//
//  WindowedOperator.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

/// An operation on the surface of a device: its screen, or the window it names where the
/// device has windows.
protocol WindowedOperator: Operator {
    var window: Int? { get }
}

extension WindowedOperator {
    func refuseUnfit(for surface: Surface) throws {
        switch (surface, window) {
        case (.window, nil):
            throw DigitError.windowUnnamed
        
        case let (.screen, window?):
            throw DigitError.windowOnSimulator(window)
        
        case (.window, _), (.screen, nil):
            return
        }
    }
}
