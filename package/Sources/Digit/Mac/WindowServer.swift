//
//  WindowServer.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

/// What macOS tells of the windows of every process, and of the session they are in.
protocol WindowServer: Sendable {
    var isLocked: Bool { get }
    
    /// The windows on a display's current Space from the front to the back, then the others.
    func windows() throws -> [ServerWindow]
    
    /// Whether the window is there, shown or not. One its application closed is not, though
    /// the application can still have it.
    func isThere(_ window: Int) throws -> Bool
}
