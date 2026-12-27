//
//  WindowedOperator.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

/// An operation on the screen of a simulator, and on the window it names of a Mac.
protocol WindowedOperator: Operator {
    var window: Int? { get }
}

extension WindowedOperator {
    func refuseUnfit(for kind: DeviceKind) throws {
        switch (kind, window) {
        case (.mac, nil):
            throw DigitError.windowUnnamed
        
        case let (.simulator, window?):
            throw DigitError.windowOnSimulator(window)
        
        case (.mac, _), (.simulator, nil):
            return
        }
    }
}
