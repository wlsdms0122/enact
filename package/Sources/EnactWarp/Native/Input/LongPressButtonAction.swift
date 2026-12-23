//
//  LongPressButtonAction.swift
//  EnactWarp
//
//  Created by JSilver on 12/23/26.
//

import Digit
import Foundation
import Warp

struct LongPressButtonAction: EnactAction {
    enum Parameters: Int, ParameterSet {
        case button
        case duration
        
        // MARK: - Property
        var declared: Parameter {
            switch self {
            case .button:
                Parameter(name: "button")
            
            case .duration:
                Parameter(name: "duration")
            }
        }
        
        // MARK: - Initializer
        // MARK: - Public
        // MARK: - Private
    }
    
    // MARK: - Property
    static let operations: Set<Digit.Operation> = [.longPressButton]
    
    // MARK: - Initializer
    // MARK: - Public
    func act(_ invocation: Invocation<Self>, in environment: EnactEnvironment) async throws -> Warp.Value {
        try await environment.device.run(
            LongPressButtonOperator(
                try invocation.word(.button, in: EnactVocabulary.button),
                duration: try invocation.double(.duration)
            )
        )
        
        return .null
    }
    
    // MARK: - Private
}
