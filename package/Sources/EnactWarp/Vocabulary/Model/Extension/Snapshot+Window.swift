//
//  Snapshot+Window.swift
//  EnactWarp
//
//  Created by JSilver on 12/25/26.
//

import Foundation

extension Snapshot {
    /// The window it was read in, refused for one read from a screen.
    func standing() throws -> WindowSnapshot {
        guard let window else {
            throw StepFailure(.referenceUnfit, "\(named) was read from a screen, so it is in no window")
        }
        
        return window
    }
}
