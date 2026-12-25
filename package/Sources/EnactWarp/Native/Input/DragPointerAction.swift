//
//  DragPointerAction.swift
//  EnactWarp
//
//  Created by JSilver on 12/25/26.
//

import Digit
import Foundation
import Warp

struct DragPointerAction: WindowAction {
    enum Parameters: Int, ParameterSet {
        case window
        case from
        case to
        case duration
        case modifiers
        
        // MARK: - Property
        var declared: Parameter {
            switch self {
            case .window:
                Parameter(name: "window")
            
            case .from:
                Parameter(name: "from")
            
            case .to:
                Parameter(name: "to")
            
            case .duration:
                Parameter(name: "duration")
            
            case .modifiers:
                Parameter(name: "modifiers")
            }
        }
        
        // MARK: - Initializer
        // MARK: - Public
        // MARK: - Private
    }
    
    // MARK: - Property
    static let operations: Set<Digit.Operation> = [.describeScreen, .dragPointer]
    
    // MARK: - Initializer
    // MARK: - Public
    func window(of invocation: Invocation<Self>) throws -> WindowSnapshot { try invocation.window(.window) }
    
    func act(
        _ invocation: Invocation<Self>,
        in window: WindowSnapshot,
        of environment: EnactEnvironment
    ) async throws -> Warp.Value {
        let (from, to) = (try invocation.fraction(.from), try invocation.fraction(.to))
        let modifiers = try invocation.words(.modifiers, in: EnactVocabulary.modifier)
        let screen = try await environment.device.run(DescribeScreenOperator(window: window.number))
        let stroke = try Stroke(
            start: screen.point(at: from),
            end: screen.point(at: to),
            duration: try invocation.double(.duration)
        )
        
        try await environment.device.run(
            DragPointerOperator(
                window: window.number,
                from: stroke.start,
                steps: [.move(to: stroke.end, duration: stroke.duration)],
                modifiers: modifiers
            )
        )
        
        return .null
    }
    
    // MARK: - Private
}
