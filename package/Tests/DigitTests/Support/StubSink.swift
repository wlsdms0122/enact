//
//  StubSink.swift
//  DigitTests
//
//  Created by JSilver on 12/26/26.
//

import Foundation

/// Takes what a stream gives, or blocks at the first of it until it is let go.
final class StubSink: @unchecked Sendable {
    // MARK: - Property
    var taken: [Data] { condition.withLock { datas } }
    
    private let condition = NSCondition()
    private var datas: [Data] = []
    private var isBlocked: Bool
    
    // MARK: - Initializer
    init(isBlocked: Bool = false) {
        self.isBlocked = isBlocked
    }
    
    // MARK: - Public
    func take(_ data: Data) {
        condition.withLock {
            datas.append(data)
            
            while isBlocked { condition.wait() }
        }
    }
    
    func letGo() {
        condition.withLock {
            isBlocked = false
            condition.broadcast()
        }
    }
    
    // MARK: - Private
}
