//
//  PerformActionAction.swift
//  EnactWarp
//
//  Created by JSilver on 12/25/26.
//

import Digit
import Foundation
import Warp

struct PerformActionAction: EnactAction {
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
    static let operations: Set<Digit.Operation> = [.describeUI, .describeScreen, .performAction]
    
    static let surface: Surface? = nil
    
    // MARK: - Initializer
    // MARK: - Public
    func act(_ invocation: Invocation<Self>, in environment: EnactEnvironment) async throws -> Warp.Value {
        let snapshot = try invocation.snapshot(.on)
        let action = try invocation.text(.action)
        let window = snapshot.window
        
        guard try await environment.device.supports(.performAction, on: window == nil ? .screen : .window) else {
            throw StepFailure(
                .referenceUnfit,
                "\(snapshot.named) is in \(window == nil ? "no window" : "a window"), and this device does an action "
                    + "of an element \(window == nil ? "in one" : "of its screen")"
            )
        }
        
        if let window { environment.windows.give(window) }
        
        guard snapshot.actions.contains(action) else {
            let offered = snapshot.actions.isEmpty ? "none" : snapshot.actions.joined(separator: ", ")
            
            throw StepFailure(.referenceUnfit, "\(snapshot.named) offers no action '\(action)'. It offers: \(offered)")
        }
        
        let point = try await snapshot.acting(on: environment.device, in: window?.number)
        
        try await environment.device.run(PerformActionOperator(window: window?.number, at: point, action: action))
        
        return .null
    }
    
    // MARK: - Private
}
