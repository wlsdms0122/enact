//
//  PointerGestureAction.swift
//  EnactWarp
//
//  Created by JSilver on 12/26/26.
//

import Digit
import Foundation
import Warp

struct PointerGestureAction: WindowAction {
    enum Parameters: Int, ParameterSet {
        case window
        case from
        case steps
        case button
        case modifiers
        
        // MARK: - Property
        var declared: Parameter {
            switch self {
            case .window:
                Parameter(name: "window")
            
            case .from:
                Parameter(name: "from")
            
            case .steps:
                Parameter(name: "steps")
            
            case .button:
                Parameter(name: "button")
            
            case .modifiers:
                Parameter(name: "modifiers")
            }
        }
        
        // MARK: - Initializer
        // MARK: - Public
        // MARK: - Private
    }
    
    // MARK: - Property
    static let operations: Set<Digit.Operation> = [.describeScreen, .dragPointer]
    
    // MARK: - Initializer
    // MARK: - Public
    func window(of invocation: Invocation<Self>) throws -> WindowSnapshot { try invocation.window(.window) }
    
    func act(
        _ invocation: Invocation<Self>,
        in window: WindowSnapshot,
        of environment: EnactEnvironment
    ) async throws -> Warp.Value {
        let button = try invocation.word(.button, in: EnactVocabulary.pointerButton)
        let modifiers = try invocation.words(.modifiers, in: EnactVocabulary.modifier)
        let screen = try await environment.device.run(DescribeScreenOperator(window: window.number))
        
        try await environment.device.run(
            DragPointerOperator(
                window: window.number,
                from: screen.point(at: try invocation.fraction(.from)),
                steps: try invocation.steps(.steps, on: screen),
                button: button,
                modifiers: modifiers
            )
        )
        
        return .null
    }
    
    // MARK: - Private
}
