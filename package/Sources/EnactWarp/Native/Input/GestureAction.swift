//
//  GestureAction.swift
//  EnactWarp
//
//  Created by JSilver on 12/24/26.
//

import Digit
import Foundation
import Warp

struct GestureAction: EnactAction {
    enum Parameters: Int, ParameterSet {
        case from
        case steps
        
        // MARK: - Property
        var declared: Parameter {
            switch self {
            case .from:
                Parameter(name: "from")
            
            case .steps:
                Parameter(name: "steps")
            }
        }
        
        // MARK: - Initializer
        // MARK: - Public
        // MARK: - Private
    }
    
    // MARK: - Property
    static let operations: Set<Digit.Operation> = [.describeScreen, .gesture]
    
    // MARK: - Initializer
    // MARK: - Public
    func act(_ invocation: Invocation<Self>, in environment: EnactEnvironment) async throws -> Warp.Value {
        let screen = try await environment.device.run(DescribeScreenOperator())
        
        try await environment.device.run(
            GestureOperator(
                from: screen.point(at: try invocation.fraction(.from)),
                steps: try invocation.steps(.steps, on: screen)
            )
        )
        
        return .null
    }
    
    // MARK: - Private
}
