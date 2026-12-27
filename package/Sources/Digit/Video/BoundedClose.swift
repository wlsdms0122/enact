//
//  BoundedClose.swift
//  Digit
//
//  Created by JSilver on 12/26/26.
//

import Foundation

/// Asks for a close and waits for it, and has it given up where it takes too long. It returns
/// only once the close is done or has been given up, however long either takes.
struct BoundedClose: Sendable {
    // MARK: - Property
    let seconds: Double
    
    // MARK: - Initializer
    // MARK: - Public
    /// Whether it was done in time. `giveUp` blocks until nothing of the close goes on.
    func run(
        closing close: (@escaping @Sendable () -> Void) -> Void,
        givingUp giveUp: @escaping @Sendable () -> Void
    ) async -> Bool {
        let (ends, end) = AsyncStream<Bool>.makeStream()
        let queue = DispatchQueue(label: "digit.video.close")
        let late = DispatchWorkItem {
            giveUp()
            end.yield(false)
        }
        
        close { end.yield(true) }
        queue.asyncAfter(deadline: .now() + seconds, execute: late)
        
        // A task of its own, as a cancelled one would not wait.
        let isDone = await Task { await ends.first { _ in true } ?? false }.value
        
        guard isDone else { return false }
        
        late.cancel()
        
        // One that is being given up already is waited for.
        return await withCheckedContinuation { continuation in
            queue.async { continuation.resume(returning: true) }
        }
    }
    
    // MARK: - Private
}
