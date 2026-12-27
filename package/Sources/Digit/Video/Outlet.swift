//
//  Outlet.swift
//  Digit
//
//  Created by JSilver on 12/26/26.
//

import Foundation

/// Hands what a recording gives to whoever takes it, in order and on a queue of its own, so the
/// one that gives waits for nobody.
final class Outlet<Given: Sendable>: @unchecked Sendable {
    // MARK: - Property
    /// How much may wait to be taken, in times it was given.
    private static var room: Int { 30 }
    /// How long what still waits is given for once the recording has ended.
    private static var patience: Double { 2 }
    
    var hasRoom: Bool { condition.withLock { waiting < Self.room } }
    
    private let sink: @Sendable (Given) -> Void
    private let queue = DispatchQueue(label: "digit.outlet")
    private let condition = NSCondition()
    
    private var waiting = 0
    private var isEnding = false
    private var isAbandoned = false
    
    // MARK: - Initializer
    /// `sink` may block.
    init(to sink: @escaping @Sendable (Given) -> Void) {
        self.sink = sink
    }
    
    // MARK: - Public
    func give(_ given: Given) {
        condition.withLock { waiting += 1 }
        
        queue.async { [self] in
            guard !condition.withLock({ isAbandoned }) else { return }
            
            sink(given)
            
            condition.withLock {
                waiting -= 1
                condition.broadcast()
            }
        }
    }
    
    /// Blocks while there is no room, until `end`. It is for one that has no other way to be
    /// told to give less.
    func giveInTurn(_ given: Given) {
        condition.withLock {
            while waiting >= Self.room, !isEnding { condition.wait() }
        }
        
        give(given)
    }
    
    /// Lets go of whoever waits for room.
    func end() {
        condition.withLock {
            isEnding = true
            condition.broadcast()
        }
    }
    
    /// Waits for what was given to be taken, for so long. Once this returns `sink` is not called
    /// again, and where this throws a call of it may still be blocked.
    func close() async throws {
        end()
        
        let isTaken = await BoundedClose(seconds: Self.patience).run(
            closing: { [queue] done in queue.async(execute: done) },
            givingUp: { [self] in condition.withLock { isAbandoned = true } }
        )
        
        guard isTaken else {
            throw DigitError.recordingFailed(reason: "whoever reads the recording did not take all of it")
        }
    }
    
    // MARK: - Private
}
