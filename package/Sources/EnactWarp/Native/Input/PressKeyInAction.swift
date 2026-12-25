//
//  PressKeyInAction.swift
//  EnactWarp
//
//  Created by JSilver on 12/25/26.
//

import Digit
import Foundation
import Warp

struct PressKeyInAction: WindowAction {
    enum Parameters: Int, ParameterSet {
        case window
        case key
        case modifiers
        
        // MARK: - Property
        var declared: Parameter {
            switch self {
            case .window:
                Parameter(name: "window")
            
            case .key:
                Parameter(name: "key")
            
            case .modifiers:
                Parameter(name: "modifiers")
            }
        }
        
        // MARK: - Initializer
        // MARK: - Public
        // MARK: - Private
    }
    
    // MARK: - Property
    static let operations: Set<Digit.Operation> = [.pressKey]
    
    // MARK: - Initializer
    // MARK: - Public
    func window(of invocation: Invocation<Self>) throws -> WindowSnapshot { try invocation.window(.window) }
    
    func act(
        _ invocation: Invocation<Self>,
        in window: WindowSnapshot,
        of environment: EnactEnvironment
    ) async throws -> Warp.Value {
        try await environment.device.run(
            PressKeyOperator(
                window: window.number,
                press: try invocation.keyPress(.key),
                modifiers: try invocation.words(.modifiers, in: EnactVocabulary.modifier)
            )
        )
        
        return .null
    }
    
    // MARK: - Private
}
