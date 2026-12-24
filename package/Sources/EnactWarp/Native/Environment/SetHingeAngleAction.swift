//
//  SetHingeAngleAction.swift
//  EnactWarp
//
//  Created by JSilver on 12/24/26.
//

import Digit
import Foundation
import Warp

struct SetHingeAngleAction: EnactAction {
    enum Parameters: Int, ParameterSet {
        case degrees
        
        // MARK: - Property
        var declared: Parameter {
            switch self {
            case .degrees:
                Parameter(name: "degrees")
            }
        }
        
        // MARK: - Initializer
        // MARK: - Public
        // MARK: - Private
    }
    
    // MARK: - Property
    static let operations: Set<Digit.Operation> = [.setHingeAngle]
    
    // MARK: - Initializer
    // MARK: - Public
    func act(_ invocation: Invocation<Self>, in environment: EnactEnvironment) async throws -> Warp.Value {
        try await environment.device.run(SetHingeAngleOperator(degrees: try invocation.double(.degrees)))
        
        return .null
    }
    
    // MARK: - Private
}
