//
//  ActivateAppAction.swift
//  EnactWarp
//
//  Created by JSilver on 12/23/26.
//

import Digit
import Foundation
import Warp

struct ActivateAppAction: EnactAction {
    enum Parameters: Int, ParameterSet {
        case bundleID
        
        // MARK: - Property
        var declared: Parameter {
            switch self {
            case .bundleID:
                Parameter(name: "bundle_id")
            }
        }
        
        // MARK: - Initializer
        // MARK: - Public
        // MARK: - Private
    }
    
    // MARK: - Property
    static let operations: Set<Digit.Operation> = [.activateApp]
    
    // MARK: - Initializer
    // MARK: - Public
    func act(_ invocation: Invocation<Self>, in environment: EnactEnvironment) async throws -> Warp.Value {
        try await environment.device.run(ActivateAppOperator(bundleID: try invocation.text(.bundleID)))
        
        return .null
    }
    
    // MARK: - Private
}
