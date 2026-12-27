//
//  MacRecordingTests.swift
//  DigitTests
//
//  Created by JSilver on 12/26/26.
//

@testable import Digit
import Foundation
import Testing

@Suite("A window of a Mac is recorded and streamed until it is stopped or gone")
struct MacRecordingTests {
    // MARK: - Property
    private let stage = MacStage()
    private let path = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID()).mp4").path
    
    // MARK: - Initializer
    init() {
        stage.add(window: 7, of: 1)
    }
    
    // MARK: - Test
    @Test("a video begins with the window as it is, the work runs once that is written, and it ends capture first")
    func records() async throws {
        // Given
        let sut = stage.device()
        let film = stage.film
        stage.encoder.watch = { line in
            if line.hasPrefix("closed") { #expect(film.hasEnded) }
        }
        
        // When
        let recorded = try await sut.recordVideo(of: 7, to: path) { [stage] in stage.encoder.log }
        
        // Then
        #expect(try recorded.outcome.get() == ["1@0"])
        #expect(recorded.lost == nil)
        #expect(stage.encoder.log.count == 2)
        #expect(stage.encoder.log.last?.hasPrefix("closed@") == true)
    }
    
    @Test("a video is refused as a screenshot is, with nothing begun", arguments: [
        "no window", "another Space", "locked", "no permission", "unnamed"
    ])
    func refusesAsAScreenshotIs(_ why: String) async throws {
        // Given
        var window: Int? = 7
        
        switch why {
        case "no window": window = 8
        case "another Space":
            window = 9
            stage.server.append(ServerWindow(number: 9, process: 1, frame: .nowhere, isShown: false))
        case "locked": stage.isLocked = true
        case "no permission": stage.permitted = [.control]
        default: window = nil
        }
        
        let sut = stage.device()
        
        // When
        let named = window
        let picture = await #expect(throws: DigitError.self) { try await sut.run(ScreenshotOperator(window: named)) }
        let stream = await #expect(throws: DigitError.self) {
            try await sut.run(StreamVideoOperator(window: named) { _ in })
        }
        let video = await #expect(throws: (any Error).self) {
            try await sut.recordVideo(of: named, to: path) { Issue.record("the work ran") }
        }
        
        // Then
        let reason = (video as? UnstartedRecording)?.reason ?? video as? DigitError
        
        #expect("\(try #require(stream))" == "\(try #require(picture))")
        #expect("\(try #require(reason))" == "\(try #require(picture))")
        #expect(!stage.film.hasBegun)
        #expect(stage.encoder.sizes.isEmpty)
    }
    
    @Test("a start that fails makes no video, and leaves no capture running", arguments: ["picture", "capture", "encoder", "first frame"])
    func startsWholeOrNot(_ failing: String) async {
        // Given
        let refusal = DigitError.recordingFailed(reason: "stub")
        
        switch failing {
        case "picture": stage.film.shade = nil
        case "capture": stage.film.beginning = refusal
        case "encoder": stage.encoder.refusal = refusal
        default: stage.encoder.failing = 0
        }
        
        let sut = stage.device()
        
        // When
        await #expect(throws: UnstartedRecording.self) {
            try await sut.recordVideo(of: 7, to: path) { Issue.record("the work ran") }
        }
        
        // Then
        #expect(stage.film.hasBegun == stage.film.hasEnded || failing == "capture")
        #expect(stage.encoder.log == (failing == "first frame" ? ["dropped"] : []))
    }
    
    @Test("a window that closes ends the video, which is closed with what was written, and the work goes on")
    func losesAClosedWindow() async throws {
        // Given
        let sut = stage.device()
        
        // When
        let recorded = try await sut.recordVideo(of: 7, to: path) { [stage] in
            stage.closed = [7]
            stage.film.give { reading in reading.isSuspended = true }
            
            while stage.encoder.log.last?.hasPrefix("closed@") != true { try await Task.sleep(for: .milliseconds(2)) }
            
            return "went on"
        }
        
        // Then
        #expect(try recorded.outcome.get() == "went on")
        #expect(recorded.lost != nil)
    }
    
    @Test("a video a write fails in is closed with what was written, one that cannot be closed is given up, and both are lost", arguments: [true, false])
    func losesAFailedWrite(_ isWrite: Bool) async throws {
        // Given
        if isWrite { stage.encoder.failing = 1 } else { stage.encoder.closing = .recordingFailed(reason: "stub") }
        
        let sut = stage.device()
        
        // When
        let recorded = try await sut.recordVideo(of: 7, to: path, stoppingWhenLost: true) { [stage] in
            guard isWrite else { return }
            
            let moment = ProcessInfo.processInfo.systemUptime + 1
            stage.film.give { reading in reading.frame = Frame(picture: .shaded(2), moment: moment...moment) }
            
            while true { try await Task.sleep(for: .milliseconds(2)) }
        }
        
        // Then
        #expect(recorded.lost != nil)
        #expect(stage.film.hasEnded)
        #expect(stage.encoder.log.count == 2)
        #expect(stage.encoder.log.first == "1@0")
        #expect(stage.encoder.log.last?.hasPrefix(isWrite ? "closed@" : "dropped") == true)
    }
    
    @Test("a window is recorded beside itself, and a stream beside both")
    func recordsAnyNumber() async throws {
        // Given
        let sut = stage.device()
        let path = path
        
        // When
        let outer = try await sut.recordVideo(of: 7, to: path) {
            let stream = try await sut.run(StreamVideoOperator(window: 7) { _ in })
            let inner = try await sut.recordVideo(of: 7, to: path) { "inner" }
            try await stream.stop()
            
            return (try inner.outcome.get(), inner.lost == nil)
        }
        
        // Then
        #expect(try outer.outcome.get() == ("inner", true))
        #expect(outer.lost == nil)
    }
    
    @Test("a video too large for macOS to encode is the largest that is not")
    func fitsTheEncoder() async throws {
        // Given
        stage.film.fit(VideoSize(width: 6000, height: 4000))
        stage.encoder.widest = 3000
        let sut = stage.device()
        
        // When
        _ = try await sut.recordVideo(of: 7, to: path) {}
        
        // Then
        #expect(stage.encoder.sizes == [VideoSize(width: 3000, height: 2000)])
        #expect(stage.film.size == VideoSize(width: 3000, height: 2000))
    }
    
    @Test("a stream gives out what is encoded, and is lost where the window goes")
    func streams() async throws {
        // Given
        let sut = stage.device()
        let (data, giving) = AsyncStream<Data>.makeStream()
        let stream = try await sut.run(StreamVideoOperator(window: 7, framesPerSecond: 100) { data in giving.yield(data) })
        
        // When
        let given = await data.prefix(3).reduce(into: Data()) { all, one in all += one }
        stage.film.give { reading in reading.end = .recordingFailed(reason: "stub") }
        let lost = await stream.lost()
        try await stream.stop()
        
        // Then
        #expect(given == Data([1, 1, 1]))
        #expect(lost != nil)
        #expect(stage.encoder.log.last?.hasPrefix("closed@") == true)
    }
    
    @Test("a stream nobody reads stops within seconds, its encoder closed, and fails", .timeLimit(.minutes(1)))
    func stopsThoughNobodyReads() async throws {
        // Given
        let frames = StubFrameEncoder()
        let sink = StubSink(isBlocked: true)
        stage.encoder.frames = frames
        let stream = try await stage.device().run(
            StreamVideoOperator(window: 7, framesPerSecond: 100) { data in sink.take(data) }
        )
        
        while frames.encoded < 30 { try await Task.sleep(for: .milliseconds(5)) }
        
        // When
        let start = ContinuousClock.now
        await #expect(throws: DigitError.self) { try await stream.stop() }
        let took = ContinuousClock.now - start
        sink.letGo()
        
        // Then
        #expect(took < .seconds(5))
        #expect(frames.encoded == 30)
        #expect(frames.isClosed)
    }
    
    @Test("a stream whose encoder is slower than its rate stops at once", .timeLimit(.minutes(1)))
    func stopsThoughItIsBehind() async throws {
        // Given
        stage.encoder.delay = .milliseconds(100)
        let stream = try await stage.device().run(StreamVideoOperator(window: 7, framesPerSecond: 60) { _ in })
        try await Task.sleep(for: .milliseconds(1000))
        
        // When
        let before = stage.encoder.log.count
        try await stream.stop()
        
        // Then
        // The one in hand, one of the moment it stopped, and the close.
        #expect(stage.encoder.log.count <= before + 3)
        #expect(stage.encoder.log.last?.hasPrefix("closed@") == true)
    }
    
    // MARK: - Public
    // MARK: - Private
}
