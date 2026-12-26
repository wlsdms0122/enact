//
//  RightClickAction.swift
//  EnactWarp
//
//  Created by JSilver on 12/25/26.
//

import Foundation
import Warp

struct RightClickAction: WindowAction {
    typealias Parameters = ClickParameters
    
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Public
    func act(
        _ invocation: Invocation<Self>,
        in window: WindowSnapshot,
        of environment: EnactEnvironment
    ) async throws -> Warp.Value {
        try await click(invocation, with: .right, in: window, of: environment)
    }
    
    // MARK: - Private
}
