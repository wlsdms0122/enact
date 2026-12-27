//
//  VideoStreamWriterTests.swift
//  DigitTests
//
//  Created by JSilver on 12/26/26.
//

@testable import Digit
import Foundation
import Testing

@Suite("A stream gives out each frame as it is encoded, and leaves out whole ones")
struct VideoStreamWriterTests {
    // MARK: - Property
    private let encoder = StubFrameEncoder()
    
    // MARK: - Initializer
    // MARK: - Test
    @Test("a frame is out once it is written, and none waits for the next", arguments: VideoFormat.allCases)
    func holdsNone(_ format: VideoFormat) async throws {
        // Given
        let sink = StubSink()
        let sut = try writer(format, to: sink)
        
        // When / Then
        for (index, shade) in ([7, 8, 9] as [UInt8]).enumerated() {
            #expect(try await sut.write(VideoFrame(picture: .shaded(shade), tick: index * 9000)))
            
            for _ in 0..<500 where sink.taken.count <= index { try await Task.sleep(for: .milliseconds(1)) }
            
            #expect(sink.taken.count == index + 1)
            #expect(sink.taken.last?.range(of: Data([0x65, shade, 0xAB, 0xCD])) != nil)
        }
        
        try await sut.close(at: 0)
        #expect(encoder.isClosed)
    }
    
    @Test("one the encoder left out is told")
    func tellsWhatIsLeftOut() async throws {
        // Given
        encoder.leavingOut = [8]
        let sink = StubSink()
        let sut = try writer(.h264, to: sink)
        
        // When
        let first = try await sut.write(VideoFrame(picture: .shaded(8), tick: 0))
        let again = try await sut.write(VideoFrame(picture: .shaded(8), tick: 1))
        try await sut.close(at: 0)
        
        // Then
        #expect(!first)
        #expect(again)
        #expect(sink.taken.count == 1)
    }
    
    @Test("while nobody takes it a frame is left out before it is encoded, and the encoder closes all the same", .timeLimit(.minutes(1)))
    func leavesOutWhatNobodyTakes() async throws {
        // Given
        let sink = StubSink(isBlocked: true)
        let sut = try writer(.fmp4, to: sink)
        
        // When
        var written = 0
        
        for tick in 0..<100 where try await sut.write(VideoFrame(picture: .shaded(1), tick: tick)) { written += 1 }
        
        await #expect(throws: DigitError.self) { try await sut.close(at: 0) }
        // A second is no second wait.
        await sut.drop()
        sink.letGo()
        
        // Then
        #expect(written == 30)
        #expect(encoder.encoded == 30)
        #expect(encoder.isClosed)
    }
    
    // MARK: - Public
    // MARK: - Private
    private func writer(_ format: VideoFormat, to sink: StubSink) throws -> VideoStreamWriter {
        try VideoStreamWriter(format: format, size: VideoSize(width: 4, height: 2), encoder: encoder) { data in
            sink.take(data)
        }
    }
}
