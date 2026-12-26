//
//  ScreenshotOfAction.swift
//  EnactWarp
//
//  Created by JSilver on 12/25/26.
//

import Digit
import Foundation
import Warp

struct ScreenshotOfAction: WindowAction {
    enum Parameters: Int, ParameterSet {
        case window
        case name
        
        // MARK: - Property
        var declared: Parameter {
            switch self {
            case .window:
                Parameter(name: "window")
            
            case .name:
                Parameter(name: "name")
            }
        }
        
        // MARK: - Initializer
        // MARK: - Public
        // MARK: - Private
    }
    
    // MARK: - Property
    static let operations: Set<Digit.Operation> = [.screenshot]
    
    // MARK: - Initializer
    // MARK: - Public
    func window(of invocation: Invocation<Self>) throws -> WindowSnapshot { try invocation.window(.window) }
    
    func act(
        _ invocation: Invocation<Self>,
        in window: WindowSnapshot,
        of environment: EnactEnvironment
    ) async throws -> Warp.Value {
        let image = try await environment.device.run(ScreenshotOperator(window: window.number, format: .png))
        
        return .string(try await environment.outputDirectory.write(screenshot: image, named: invocation.string(.name)))
    }
    
    // MARK: - Private
}
