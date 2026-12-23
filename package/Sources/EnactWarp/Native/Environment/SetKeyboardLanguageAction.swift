//
//  SetKeyboardLanguageAction.swift
//  EnactWarp
//
//  Created by JSilver on 12/23/26.
//

import Digit
import Foundation
import Warp

struct SetKeyboardLanguageAction: EnactAction {
    enum Parameters: Int, ParameterSet {
        case language
        
        // MARK: - Property
        var declared: Parameter {
            switch self {
            case .language:
                Parameter(name: "language")
            }
        }
        
        // MARK: - Initializer
        // MARK: - Public
        // MARK: - Private
    }
    
    // MARK: - Property
    static let operations: Set<Digit.Operation> = [.setKeyboardLanguage]
    
    // MARK: - Initializer
    // MARK: - Public
    func act(_ invocation: Invocation<Self>, in environment: EnactEnvironment) async throws -> Warp.Value {
        try await environment.device.run(try SetKeyboardLanguageOperator(try invocation.text(.language)))
        
        return .null
    }
    
    // MARK: - Private
}
