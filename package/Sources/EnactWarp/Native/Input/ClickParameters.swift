//
//  ClickParameters.swift
//  EnactWarp
//
//  Created by JSilver on 12/25/26.
//

import Foundation
import Warp

/// What every verb that clicks takes.
enum ClickParameters: Int, ParameterSet {
    case on
    case at
    case modifiers
    
    // MARK: - Property
    var declared: Parameter {
        switch self {
        case .on:
            Parameter(name: "on")
        
        case .at:
            Parameter(name: "at")
        
        case .modifiers:
            Parameter(name: "modifiers")
        }
    }
    
    // MARK: - Initializer
    // MARK: - Public
    // MARK: - Private
}
