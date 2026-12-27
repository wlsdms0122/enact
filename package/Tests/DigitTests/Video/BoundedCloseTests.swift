//
//  BoundedCloseTests.swift
//  DigitTests
//
//  Created by JSilver on 12/26/26.
//

@testable import Digit
import Foundation
import Synchronization
import Testing

@Suite("A close that takes too long is given up, and nothing goes on once it returns")
struct BoundedCloseTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("one that is done in time is not given up")
    func closes() async {
        // Given
        let sut = BoundedClose(seconds: 30)
        
        // When
        let isDone = await sut.run(closing: { done in done() }, givingUp: { Issue.record("it was given up") })
        
        // Then
        #expect(isDone)
    }
    
    @Test("one that never ends is given up, which is waited for however long it takes", arguments: [false, true])
    func givesUp(_ isCancelled: Bool) async {
        // Given
        let sut = BoundedClose(seconds: 0.05)
        let given = Atomic(false)
        
        // When
        let running = Task {
            await sut.run(
                closing: { _ in },
                givingUp: {
                    Thread.sleep(forTimeInterval: 0.2)
                    given.store(true, ordering: .sequentiallyConsistent)
                }
            )
        }
        
        if isCancelled { running.cancel() }
        
        let isDone = await running.value
        
        // Then
        let isGiven = given.load(ordering: .sequentiallyConsistent)
        
        #expect(!isDone)
        #expect(isGiven)
    }
    
    @Test("one that ends while it is given up returns after both")
    func waitsForBoth() async {
        // Given
        let sut = BoundedClose(seconds: 0.05)
        let given = Atomic(false)
        
        // When
        _ = await sut.run(
            closing: { done in DispatchQueue.global().asyncAfter(deadline: .now() + 0.1) { done() } },
            givingUp: {
                Thread.sleep(forTimeInterval: 0.3)
                given.store(true, ordering: .sequentiallyConsistent)
            }
        )
        
        // Then
        let isGiven = given.load(ordering: .sequentiallyConsistent)
        
        #expect(isGiven)
    }
    
    // MARK: - Public
    // MARK: - Private
}
