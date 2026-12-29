//
//  PerformActionOperator+Simulator.swift
//  Digit
//
//  Created by JSilver on 12/30/26.
//

import Foundation

extension PerformActionOperator {
    // MARK: - Public
    /// Refused where none of the actions an application gives an element is of its name, or
    /// where more than one is, as nothing says which of them is meant.
    func refuseUnfit(among names: [String]) throws {
        let count = names.count { name in name == action }
        
        guard count > 0 else {
            throw DigitError.actionFailed(action, reason: "no element at the point offers it")
        }
        
        guard count == 1 else {
            throw DigitError.actionFailed(action, reason: "the application gives the element \(count) actions of that name")
        }
    }
    
    // MARK: - Private
}
