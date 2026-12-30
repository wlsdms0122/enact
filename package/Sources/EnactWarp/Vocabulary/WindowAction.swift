//
//  WindowAction.swift
//  EnactWarp
//
//  Created by JSilver on 12/25/26.
//

import Digit
import Foundation
import Warp

/// A native verb that acts in one window of a Mac: the one it is given, or the one a snapshot
/// it is given was read in.
protocol WindowAction: EnactAction {
    func window(of invocation: Invocation<Self>) throws -> WindowSnapshot
    
    func act(
        _ invocation: Invocation<Self>,
        in window: WindowSnapshot,
        of environment: EnactEnvironment
    ) async throws -> Warp.Value
}

extension WindowAction {
    static var surface: Surface? { .window }
    
    func act(_ invocation: Invocation<Self>, in environment: EnactEnvironment) async throws -> Warp.Value {
        let window = try window(of: invocation)
        
        environment.windows.give(window)
        
        return try await act(invocation, in: window, of: environment)
    }
}
