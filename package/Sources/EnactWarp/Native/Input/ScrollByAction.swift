//
//  ScrollByAction.swift
//  EnactWarp
//
//  Created by JSilver on 12/25/26.
//

import Digit
import Foundation
import Warp

/// Turns the wheel over a snapshot, at the middle of the part of it the window shows where no
/// point is given.
struct ScrollByAction: WindowAction {
    enum Parameters: Int, ParameterSet {
        case on
        case at
        case x
        case y
        case modifiers
        
        // MARK: - Property
        var declared: Parameter {
            switch self {
            case .on:
                Parameter(name: "on")
            
            case .at:
                Parameter(name: "at")
            
            case .x:
                Parameter(name: "x")
            
            case .y:
                Parameter(name: "y")
            
            case .modifiers:
                Parameter(name: "modifiers")
            }
        }
        
        // MARK: - Initializer
        // MARK: - Public
        // MARK: - Private
    }
    
    // MARK: - Property
    static let operations: Set<Digit.Operation> = [.describeScreen, .scroll]
    
    // MARK: - Initializer
    // MARK: - Public
    func window(of invocation: Invocation<Self>) throws -> WindowSnapshot { try invocation.snapshot(.on).standing() }
    
    func act(
        _ invocation: Invocation<Self>,
        in window: WindowSnapshot,
        of environment: EnactEnvironment
    ) async throws -> Warp.Value {
        let snapshot = try invocation.snapshot(.on)
        let fraction = invocation[.at] == .null ? nil : try invocation.fraction(.at)
        let modifiers = try invocation.words(.modifiers, in: EnactVocabulary.modifier)
        let screen = try await environment.device.run(DescribeScreenOperator(window: window.number))
        
        guard let shown = screen.visible(snapshot.frame) else {
            throw StepFailure(.referenceUnfit, "\(snapshot.named) is off the window, so there is nothing of it to scroll")
        }
        
        let point = fraction.map(snapshot.frame.point) ?? shown.center
        
        guard screen.contains(point) else {
            throw StepFailure(.referenceUnfit, "\(snapshot.named) would be scrolled at a point off the window")
        }
        
        try await environment.device.run(
            ScrollOperator(
                window: window.number,
                at: point,
                dx: try invocation.integer(.x) ?? 0,
                dy: try invocation.integer(.y) ?? 0,
                modifiers: modifiers
            )
        )
        
        return .null
    }
    
    // MARK: - Private
}
