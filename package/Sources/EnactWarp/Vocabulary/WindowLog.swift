//
//  WindowLog.swift
//  EnactWarp
//
//  Created by JSilver on 12/25/26.
//

import Foundation

/// How many windows the verbs of one run have been given, and the last of them.
package final class WindowLog: @unchecked Sendable {
    // MARK: - Property
    package var count: Int { lock.withLock { given } }
    
    private let lock = NSLock()
    private var given = 0
    private var latest: WindowSnapshot?
    
    // MARK: - Initializer
    package init() {}
    
    // MARK: - Public
    func give(_ window: WindowSnapshot) {
        lock.withLock {
            given += 1
            latest = window
        }
    }
    
    /// The last window given, nil where none has been since the count was this.
    package func last(since count: Int) -> WindowSnapshot? {
        lock.withLock { given > count ? latest : nil }
    }
    
    // MARK: - Private
}
