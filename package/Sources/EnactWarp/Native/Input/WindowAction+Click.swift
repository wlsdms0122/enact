//
//  WindowAction+Click.swift
//  EnactWarp
//
//  Created by JSilver on 12/25/26.
//

import Digit
import Foundation
import Warp

extension WindowAction where Parameters == ClickParameters {
    static var operations: Set<Digit.Operation> { [.describeScreen, .describeUI, .click] }
    
    func window(of invocation: Invocation<Self>) throws -> WindowSnapshot {
        try invocation.snapshot(.on).standing()
    }
    
    func click(
        _ invocation: Invocation<Self>,
        with button: PointerButton = .left,
        count: Int = 1,
        in window: WindowSnapshot,
        of environment: EnactEnvironment
    ) async throws -> Warp.Value {
        let snapshot = try invocation.snapshot(.on)
        let fraction = invocation[.at] == .null ? nil : try invocation.fraction(.at)
        let modifiers = try invocation.words(.modifiers, in: EnactVocabulary.modifier)
        let point = try await snapshot.pressed(at: fraction, on: environment.device, in: window.number)
        
        try await environment.device.run(
            ClickOperator(window: window.number, at: point, button: button, count: count, modifiers: modifiers)
        )
        
        return .null
    }
}
