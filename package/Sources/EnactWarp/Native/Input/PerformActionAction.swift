//
//  PerformActionAction.swift
//  EnactWarp
//
//  Created by JSilver on 12/25/26.
//

import Digit
import Foundation
import Warp

struct PerformActionAction: WindowAction {
    enum Parameters: Int, ParameterSet {
        case on
        case action
        
        // MARK: - Property
        var declared: Parameter {
            switch self {
            case .on:
                Parameter(name: "on")
            
            case .action:
                Parameter(name: "action")
            }
        }
        
        // MARK: - Initializer
        // MARK: - Public
        // MARK: - Private
    }
    
    // MARK: - Property
    static let operations: Set<Digit.Operation> = [.describeScreen, .describeUI, .performAction]
    
    // MARK: - Initializer
    // MARK: - Public
    func window(of invocation: Invocation<Self>) throws -> WindowSnapshot { try invocation.snapshot(.on).standing() }
    
    func act(
        _ invocation: Invocation<Self>,
        in window: WindowSnapshot,
        of environment: EnactEnvironment
    ) async throws -> Warp.Value {
        let snapshot = try invocation.snapshot(.on)
        let action = try invocation.text(.action)
        
        guard snapshot.actions.contains(action) else {
            let offered = snapshot.actions.isEmpty ? "none" : snapshot.actions.joined(separator: ", ")
            
            throw StepFailure(.referenceUnfit, "\(snapshot.named) offers no action '\(action)'. It offers: \(offered)")
        }
        
        let point = try await snapshot.pressed(at: nil, on: environment.device, in: window.number)
        
        try await environment.device.run(PerformActionOperator(window: window.number, at: point, action: action))
        
        return .null
    }
    
    // MARK: - Private
}
