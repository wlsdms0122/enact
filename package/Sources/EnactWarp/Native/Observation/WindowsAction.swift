//
//  WindowsAction.swift
//  EnactWarp
//
//  Created by JSilver on 12/25/26.
//

import Digit
import Foundation
import Warp

struct WindowsAction: EnactAction {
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
    static let operations: Set<Digit.Operation> = [.listWindows]
    
    // MARK: - Initializer
    // MARK: - Public
    func act(_ invocation: Invocation<Self>, in environment: EnactEnvironment) async throws -> Warp.Value {
        let windows = try await environment.device.run(
            ListWindowsOperator(bundleID: try invocation[.bundleID].optionalText())
        )
        
        return .array(try windows.map { window in try WindowSnapshot(window).value })
    }
    
    // MARK: - Private
}
