//
//  StubClock.swift
//  DigitTests
//
//  Created by JSilver on 12/26/26.
//

import Foundation

/// A clock that stands where a test puts it.
final class StubClock: @unchecked Sendable {
    // MARK: - Property
    var now: Double {
        get { lock.withLock { moment } }
        set { lock.withLock { moment = newValue } }
    }
    
    private let lock = NSLock()
    private var moment: Double
    
    // MARK: - Initializer
    init(_ moment: Double) {
        self.moment = moment
    }
    
    // MARK: - Public
    // MARK: - Private
}
