//
//  Workspace+LatestProcess.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

extension Workspace {
    /// The one an application of several processes is taken as, which was launched last.
    func latestProcess(of bundleID: String) -> Int32? {
        processes(of: bundleID)
            .max { one, other in
                (one.launched ?? .distantPast, one.identifier) < (other.launched ?? .distantPast, other.identifier)
            }?
            .identifier
    }
}
