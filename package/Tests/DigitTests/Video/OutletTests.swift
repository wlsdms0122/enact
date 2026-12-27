//
//  OutletTests.swift
//  DigitTests
//
//  Created by JSilver on 12/26/26.
//

@testable import Digit
import Foundation
import Synchronization
import Testing

@Suite("What a stream gives is taken apart from it, and its end waits for nobody for long")
struct OutletTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("what is given is taken in order, and all of it before a close returns")
    func gives() async throws {
        // Given
        let sink = StubSink()
        let sut = Outlet { data in sink.take(data) }
        
        // When
        for one in 0..<100 as Range<UInt8> { sut.give(Data([one])) }
        try await sut.close()
        
        // Then
        #expect(sink.taken == (0..<100 as Range<UInt8>).map { one in Data([one]) })
        #expect(sut.hasRoom)
    }
    
    @Test("where nobody takes it, giving does not block, there is room for no more than 30, and a close gives up", .timeLimit(.minutes(1)))
    func givesUp() async throws {
        // Given
        let sink = StubSink(isBlocked: true)
        let sut = Outlet { data in sink.take(data) }
        
        // When
        for one in 0..<29 as Range<UInt8> { sut.give(Data([one])) }
        let hadRoom = sut.hasRoom
        sut.give(Data([29]))
        let hasRoom = sut.hasRoom
        await #expect(throws: DigitError.self) { try await sut.close() }
        sink.letGo()
        try await Task.sleep(for: .milliseconds(50))
        
        // Then
        #expect(hadRoom)
        #expect(!hasRoom)
        // Only what it was blocked at.
        #expect(sink.taken == [Data([0])])
    }
    
    @Test("one that waits for its turn is let go of by the end", .timeLimit(.minutes(1)))
    func letsGo() async throws {
        // Given
        let sink = StubSink(isBlocked: true)
        let sut = Outlet { data in sink.take(data) }
        let given = Mutex(0)
        let (ends, end) = AsyncStream<Void>.makeStream()
        
        // When
        Thread.detachNewThread {
            for one in 0..<31 as Range<UInt8> {
                sut.giveInTurn(Data([one]))
                given.withLock { count in count += 1 }
            }
            
            end.finish()
        }
        try await Task.sleep(for: .milliseconds(100))
        let before = given.withLock { count in count }
        sut.end()
        for await _ in ends {}
        sink.letGo()
        try await sut.close()
        
        // Then
        #expect(before == 30)
        #expect(sink.taken.count == 31)
    }
    
    // MARK: - Public
    // MARK: - Private
}
