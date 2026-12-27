//
//  DragPointerAction.swift
//  EnactWarp
//
//  Created by JSilver on 12/25/26.
//

import Digit
import Foundation
import Warp

/// Drags through every point in turn at one speed, and lets go right as it gets to the last.
struct DragPointerAction: WindowAction {
    enum Parameters: Int, ParameterSet {
        case window
        case points
        case duration
        case button
        case modifiers
        
        // MARK: - Property
        var declared: Parameter {
            switch self {
            case .window:
                Parameter(name: "window")
            
            case .points:
                Parameter(name: "points")
            
            case .duration:
                Parameter(name: "duration")
            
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
        let path = try PointPath(invocation.points(.points))
        let duration = try invocation.seconds(.duration)
        let button = try invocation.word(.button, in: EnactVocabulary.pointerButton)
        let modifiers = try invocation.words(.modifiers, in: EnactVocabulary.modifier)
        let screen = try await environment.device.run(DescribeScreenOperator(window: window.number))
        
        try await environment.device.run(
            DragPointerOperator(
                window: window.number,
                from: path.start(on: screen),
                steps: path.steps(on: screen, over: duration),
                button: button,
                modifiers: modifiers
            )
        )
        
        return .null
    }
    
    // MARK: - Private
}
