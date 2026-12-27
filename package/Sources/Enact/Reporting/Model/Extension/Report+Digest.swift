//
//  Report+Digest.swift
//  Enact
//
//  Created by JSilver on 8/16/26.
//

extension Report {
    public var digest: Report {
        var short = self
        short.steps = steps.compactMap { $0.digested }
        
        return short
    }
}
