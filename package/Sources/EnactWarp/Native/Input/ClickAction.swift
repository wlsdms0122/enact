//
//  ClickAction.swift
//  EnactWarp
//
//  Created by JSilver on 12/25/26.
//

import Foundation
import Warp

struct ClickAction: WindowAction {
    typealias Parameters = ClickParameters
    
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Public
    func act(
        _ invocation: Invocation<Self>,
        in window: WindowSnapshot,
        of environment: EnactEnvironment
    ) async throws -> Warp.Value {
        try await click(invocation, in: window, of: environment)
    }
    
    // MARK: - Private
}
