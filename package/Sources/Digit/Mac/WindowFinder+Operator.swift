//
//  WindowFinder+Operator.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

extension WindowFinder {
    func number(named operation: some WindowedOperator) throws -> Int {
        guard let number = operation.window else { throw DigitError.windowUnnamed }
        
        return number
    }
    
    func window(named operation: some WindowedOperator) throws -> FoundWindow {
        try window(number(named: operation))
    }
}
