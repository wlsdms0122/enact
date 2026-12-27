//
//  RecordOfAction.swift
//  EnactWarp
//
//  Created by JSilver on 12/26/26.
//

import Digit
import Foundation
import Warp

/// Records video of a window of a Mac while its body runs, as a recording span.
struct RecordOfAction: WindowAction {
    enum Parameters: Int, ParameterSet {
        case window
        case name
        case body
        
        // MARK: - Property
        var declared: Parameter {
            switch self {
            case .window:
                Parameter(name: "window")
            
            case .name:
                Parameter(name: "name")
            
            case .body:
                Parameter(name: "body")
            }
        }
        
        // MARK: - Initializer
        // MARK: - Public
        // MARK: - Private
    }
    
    // MARK: - Property
    static let operations: Set<Digit.Operation> = [.recordVideo]
    
    // MARK: - Initializer
    // MARK: - Public
    func window(of invocation: Invocation<Self>) throws -> WindowSnapshot { try invocation.window(.window) }
    
    func act(
        _ invocation: Invocation<Self>,
        in window: WindowSnapshot,
        of environment: EnactEnvironment
    ) async throws -> Warp.Value {
        guard case let .procedure(body) = invocation[.body] else {
            throw RunRefused("'\(invocation.selector)' was handed \(invocation[.body]) for body, where a procedure is declared")
        }
        
        return try await RecordingSpan(name: invocation.string(.name) ?? "video", pathExtension: "mp4").record(in: environment) { path in
            try await environment.device.recordVideo(of: window.number, to: path) {
                try await invocation.call(body, piece: "body")
            }
        }
    }
    
    // MARK: - Private
}
