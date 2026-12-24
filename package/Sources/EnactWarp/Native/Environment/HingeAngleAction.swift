//
//  HingeAngleAction.swift
//  EnactWarp
//
//  Created by JSilver on 12/24/26.
//

import Digit
import Foundation
import Warp

struct HingeAngleAction: EnactAction {
    typealias Parameters = NoParameters
    
    // MARK: - Property
    static let operations: Set<Digit.Operation> = [.hingeAngle]
    
    // MARK: - Initializer
    // MARK: - Public
    func act(_ invocation: Invocation<Self>, in environment: EnactEnvironment) async throws -> Warp.Value {
        .double(try await environment.device.run(HingeAngleOperator()).degrees)
    }
    
    // MARK: - Private
}
