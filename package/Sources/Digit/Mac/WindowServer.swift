//
//  WindowServer.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

// What macOS tells of the windows of every process, and of the session they are in.
protocol WindowServer: Sendable {
    var isLocked: Bool { get }
    
    // The windows on a display's current Space from the front to the back, then the others.
    func windows() throws -> [ServerWindow]
}
