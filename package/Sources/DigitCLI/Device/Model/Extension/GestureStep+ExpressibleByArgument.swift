//
//  GestureStep+ExpressibleByArgument.swift
//  DigitCLI
//
//  Created by JSilver on 12/24/26.
//

import ArgumentParser
import Digit

// `x,y,seconds` moves and `seconds` rests.
extension GestureStep: ExpressibleByArgument {
    public init?(argument: String) {
        let numbers = argument.split(separator: ",", omittingEmptySubsequences: false).map { part in Double(part) }
        let given = numbers.compactMap { number in number }.filter(\.isFinite)
        
        guard given.count == numbers.count else { return nil }
        
        switch given.count {
        case 1:
            self = .rest(duration: given[0])
        
        case 3:
            self = .move(to: Point(x: given[0], y: given[1]), duration: given[2])
        
        default:
            return nil
        }
    }
}
