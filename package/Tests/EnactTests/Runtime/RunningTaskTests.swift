//
//  RunningTaskTests.swift
//  EnactTests
//
//  Created by JSilver on 12/24/26.
//

@testable import Enact
import Foundation
import Testing
import Warp

@Suite("A running task is cancelled from inside its own body")
struct RunningTaskTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    /// The body may start before the caller holds the task, so the race is run
    /// many times over, by more callers at once than there are threads.
    @Test("a body that cancels as its first act is cancelled when the cancel returns")
    func aCancelAtOnceIsNotLost() async throws {
        // When
        let lost = try await withThrowingTaskGroup(of: Int.self) { group in
            for _ in 0..<64 {
                group.addTask {
                    var lost = 0
                    
                    for _ in 0..<2000 {
                        // Given
                        let sut = RunningTask()
                        let ran = await sut.run {
                            sut.cancel()
                            
                            return .bool(Task.isCancelled)
                        }
                        
                        if try ran.get() != .bool(true) { lost += 1 }
                    }
                    
                    return lost
                }
            }
            
            return try await group.reduce(0, +)
        }
        
        // Then
        #expect(lost == 0)
    }
    
    // MARK: - Public
    // MARK: - Private
}
