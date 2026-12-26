//
//  Implementation.swift
//  Digit
//
//  Created by JSilver on 8/16/26.
//

import Foundation

struct Implementation {
    // MARK: - Property
    let operation: Operation
    let type: ObjectIdentifier
    // Whether one device does it to its screen and another to a window.
    let isWindowed: Bool
    let body: Any
    
    // MARK: - Initializer
    // MARK: - Public
    static func perform<O: Operator>(
        _ body: @escaping (O) async throws -> O.Result
    ) -> Implementation {
        Implementation(
            operation: O.operation,
            type: ObjectIdentifier(O.self),
            isWindowed: O.self is any WindowedOperator.Type,
            body: body
        )
    }
    
    // MARK: - Private
}
