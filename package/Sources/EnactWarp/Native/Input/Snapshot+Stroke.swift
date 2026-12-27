//
//  Snapshot+Stroke.swift
//  EnactWarp
//
//  Created by JSilver on 12/23/26.
//

import Digit
import Foundation

extension Snapshot {
    // MARK: - Public
    /// The stroke that moves this snapshot's content in a direction, across the part
    /// of it the screen shows.
    func stroke(_ direction: Direction, duration: Double, on screen: Screen) throws -> Stroke {
        guard let shown = screen.visible(frame) else {
            throw StepFailure(.referenceUnfit, "\(named) is off the screen, so there is nothing of it to stroke across")
        }
        
        return try stroke(direction.path(within: shown), duration: duration, on: screen)
    }
    
    func stroke(_ path: FingerPath, duration: Double, on screen: Screen) throws -> Stroke {
        guard let clear = screen.clear(path) else {
            throw StepFailure(
                .referenceUnfit,
                "\(named) shows too little for a stroke of \(Int(Screen.shortestStroke)) points clear of the edge of the screen"
            )
        }
        
        return try Stroke(start: clear.start, end: clear.end, duration: duration)
    }
    
    // MARK: - Private
}
