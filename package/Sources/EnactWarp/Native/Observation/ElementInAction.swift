//
//  ElementInAction.swift
//  EnactWarp
//
//  Created by JSilver on 12/25/26.
//

import Digit
import Foundation
import Warp

/// Reads the element that answers at a point of a window, as `ElementAtAction` reads one of
/// the screen.
struct ElementInAction: WindowAction {
    enum Parameters: Int, ParameterSet {
        case window
        case at
        
        // MARK: - Property
        var declared: Parameter {
            switch self {
            case .window:
                Parameter(name: "window")
            
            case .at:
                Parameter(name: "at")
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
        let fraction = try invocation.fraction(.at)
        let screen = try await environment.device.run(DescribeScreenOperator(window: window.number))
        let hit = try await environment.device.run(DescribeUIOperator(window: window.number, at: screen.point(at: fraction)))
        
        guard let element = hit.first else { return .null }
        
        return try Warp.Value(Snapshot(element, at: [], in: window))
    }
    
    // MARK: - Private
}
