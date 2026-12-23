//
//  Device+Release.swift
//  Digit
//
//  Created by JSilver on 12/23/26.
//

import Foundation

extension Device {
    // What the work left down on the device is let go of however the work ends, in a
    // cancelled task too. Whoever ends a connection ends it through here.
    public func releasingInput<Result>(after work: () async throws -> Result) async throws -> Result {
        let result: Result
        
        do {
            result = try await work()
        } catch {
            try? await run(ReleaseInputOperator())
            
            throw error
        }
        
        try await run(ReleaseInputOperator())
        
        return result
    }
}
