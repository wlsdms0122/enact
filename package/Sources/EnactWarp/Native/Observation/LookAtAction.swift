//
//  LookAtAction.swift
//  EnactWarp
//
//  Created by JSilver on 12/25/26.
//

import Digit
import Foundation
import Warp

/// One read of a window, as `LookAction` is one of the screen.
struct LookAtAction: WindowAction {
    enum Parameters: Int, ParameterSet {
        case window
        
        // MARK: - Property
        var declared: Parameter {
            switch self {
            case .window:
                Parameter(name: "window")
            }
        }
        
        // MARK: - Initializer
        // MARK: - Public
        // MARK: - Private
    }
    
    // MARK: - Property
    static let operations: Set<Digit.Operation> = [.describeScreen, .describeUI]
    
    // MARK: - Initializer
    // MARK: - Public
    func window(of invocation: Invocation<Self>) throws -> WindowSnapshot { try invocation.window(.window) }
    
    func act(
        _ invocation: Invocation<Self>,
        in window: WindowSnapshot,
        of environment: EnactEnvironment
    ) async throws -> Warp.Value {
        let screen = try await environment.device.run(DescribeScreenOperator(window: window.number))
        let tree = try await environment.device.run(DescribeUIOperator(window: window.number))
        
        return try Look(screen: screen, tree: tree, window: window).value
    }
    
    // MARK: - Private
}
