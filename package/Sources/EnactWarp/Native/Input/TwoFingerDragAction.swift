//
//  TwoFingerDragAction.swift
//  EnactWarp
//
//  Created by JSilver on 12/23/26.
//

import Digit
import Foundation
import Warp

struct TwoFingerDragAction: EnactAction {
    enum Parameters: Int, ParameterSet {
        case first
        case second
        case duration
        
        // MARK: - Property
        var declared: Parameter {
            switch self {
            case .first:
                Parameter(name: "first")
            
            case .second:
                Parameter(name: "second")
            
            case .duration:
                Parameter(name: "duration")
            }
        }
        
        // MARK: - Initializer
        // MARK: - Public
        // MARK: - Private
    }
    
    // MARK: - Property
    static let operations: Set<Digit.Operation> = [.describeScreen, .twoFingerDrag]
    
    // MARK: - Initializer
    // MARK: - Public
    func act(_ invocation: Invocation<Self>, in environment: EnactEnvironment) async throws -> Warp.Value {
        let screen = try await environment.device.run(DescribeScreenOperator())
        
        try await environment.device.run(
            TwoFingerDragOperator(
                try invocation.path(.first, on: screen),
                try invocation.path(.second, on: screen),
                duration: try invocation.double(.duration)
            )
        )
        
        return .null
    }
    
    // MARK: - Private
}
