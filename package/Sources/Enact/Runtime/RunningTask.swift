//
//  RunningTask.swift
//  Enact
//
//  Created by JSilver on 10/31/26.
//

import Foundation
import Warp

/// The task a run executes in, held so that a stop noticed inside the run
/// can cancel it.
final class RunningTask: @unchecked Sendable {
    // MARK: - Property
    private let lock = NSLock()
    private var task: Task<Result<Warp.Value, any Error>, Never>?
    
    // MARK: - Initializer
    init() {}
    
    // MARK: - Public
    func run(_ body: @escaping @Sendable () async throws -> Warp.Value) async -> Result<Warp.Value, any Error> {
        // The body runs before this returns, so the task is made and held
        // under the lock a cancel from inside the body waits for.
        let task = lock.withLock {
            let task = Task { () -> Result<Warp.Value, any Error> in
                do {
                    return .success(try await body())
                } catch {
                    return .failure(error)
                }
            }
            
            self.task = task
            
            return task
        }
        
        return await withTaskCancellationHandler {
            await task.value
        } onCancel: {
            task.cancel()
        }
    }
    
    /// Cancels the task run made. Called from inside its body, the body is
    /// cancelled when this returns.
    func cancel() {
        lock.withLock { task }?.cancel()
    }
    
    // MARK: - Private
}
