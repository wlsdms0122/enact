//
//  ChooseMenuAction.swift
//  EnactWarp
//
//  Created by JSilver on 12/25/26.
//

import Digit
import Foundation
import Warp

struct ChooseMenuAction: EnactAction {
    enum Parameters: Int, ParameterSet {
        case bundleID
        case path
        
        // MARK: - Property
        var declared: Parameter {
            switch self {
            case .bundleID:
                Parameter(name: "bundle_id")
            
            case .path:
                Parameter(name: "path")
            }
        }
        
        // MARK: - Initializer
        // MARK: - Public
        // MARK: - Private
    }
    
    // MARK: - Property
    static let operations: Set<Digit.Operation> = [.chooseMenu]
    
    // MARK: - Initializer
    // MARK: - Public
    func act(_ invocation: Invocation<Self>, in environment: EnactEnvironment) async throws -> Warp.Value {
        try await environment.device.run(
            ChooseMenuOperator(bundleID: try invocation.text(.bundleID), path: try invocation.texts(.path))
        )
        
        return .null
    }
    
    // MARK: - Private
}
