//
//  ValidationError+DigitError.swift
//  DigitCLI
//
//  Created by JSilver on 12/24/26.
//

import ArgumentParser
import Digit

extension ValidationError {
    /// A refusal of what the command line gave, which a process ends with as it does with a
    /// line that does not read. Nil for any other error.
    package init?(refusing error: any Error) {
        guard let digit = error as? DigitError, digit.refusesArgument else { return nil }
        
        self.init(digit.description)
    }
}
