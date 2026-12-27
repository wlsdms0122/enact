//
//  WindowVideoTests.swift
//  DigitTests
//
//  Created by JSilver on 12/26/26.
//

@testable import Digit
import Foundation
import Testing

@Suite("What becomes of a window decides what its video holds")
struct WindowVideoTests {
    // MARK: - Property
    private let stage = MacStage()
    private let clock = StubClock(100)
    
    // MARK: - Initializer
    // MARK: - Test
    @Test("frames are written in their places, and the video ends when it is stopped")
    func writesFrames() async throws {
        // Given
        let sut = video()
        try await sut.write(frame(1, at: 100))
        
        // When
        for (shade, moment) in [(2, 101.0), (2, 101.5), (3, 102)] as [(UInt8, Double)] { try await give(shade, at: moment, to: sut) }
        
        clock.now = 105
        try await sut.finish()
        
        // Then
        #expect(stage.encoder.log == ["1@0", "2@90000", "3@180000", "closed@450000"])
        #expect(stage.film.hasEnded)
    }
    
    @Test("while macOS gives no frames the video goes on by pictures, one asked for at a time, and none after it gives them again")
    func goesOnByPictures() async throws {
        // Given
        let sut = video()
        try await sut.write(frame(1, at: 100))
        stage.film.give { reading in reading.isSuspended = true }
        
        // When
        for shade in [2, 3] as [UInt8] {
            stage.film.shade = shade
            clock.now += 1
            try await stepUntil(shade, of: sut)
        }
        
        stage.film.give { reading in reading.isSuspended = false }
        let pictures = stage.film.pictures
        clock.now = 110
        try await give(4, at: 110, to: sut)
        try await give(5, at: 111, to: sut)
        
        // Then
        #expect(stage.film.pictures <= pictures + 1)
        #expect(stage.encoder.log.map { line in line.prefix(1) } == ["1", "2", "3", "4", "5"])
    }
    
    @Test("no frame is of a time the Mac was locked, and the video goes on once it is unlocked")
    func holdsWhileLocked() async throws {
        // Given
        let sut = video()
        try await sut.write(frame(1, at: 100))
        
        // When
        stage.isLocked = true
        try await give(2, at: 101, to: sut)
        stage.film.give { reading in reading.isSuspended = true }
        #expect(try await sut.step() == nil)
        stage.isLocked = false
        // Of a moment before macOS was first seen to say that it is unlocked.
        stage.film.give { reading in reading = FilmReading(frame: self.frame(3, at: 102)) }
        clock.now = 102.5
        #expect(try await sut.step() == nil)
        try await give(4, at: 103, to: sut)
        
        // Then
        #expect(stage.encoder.log == ["1@0", "4@270000"])
        #expect(stage.film.pictures == 0)
    }
    
    @Test("at a rate the last frame is sent again while the Mac is locked")
    func repeatsWhileLocked() async throws {
        // Given
        let sut = video(framesPerSecond: 1)
        try await sut.write(frame(1, at: 100))
        stage.isLocked = true
        
        // When
        try await give(2, at: 101, to: sut)
        try await give(3, at: 102, to: sut)
        
        // Then
        #expect(stage.encoder.log == ["1@0", "1@90000", "1@180000"])
    }
    
    @Test("a window that was closed ends the video though its application runs, and one that is only not shown does not")
    func endsWithTheWindow() async throws {
        // Given
        let sut = video()
        try await sut.write(frame(1, at: 100))
        stage.film.give { reading in reading.isSuspended = true }
        
        // When
        let hidden = try await sut.step()
        stage.closed = [7]
        let closed = try await sut.step()
        
        // Then
        #expect(hidden == nil)
        #expect(closed != nil)
    }
    
    @Test("what came before macOS ended it is written")
    func writesWhatCameBefore() async throws {
        // Given
        let sut = video()
        try await sut.write(frame(1, at: 100))
        clock.now = 101
        stage.film.give { reading in
            reading.frame = self.frame(2, at: 101)
            reading.end = .recordingFailed(reason: "stub")
        }
        
        // When
        let ended = try await sut.step()
        
        // Then
        #expect(ended != nil)
        #expect(stage.encoder.log == ["1@0", "2@90000"])
    }
    
    @Test("what comes as the capture is stopped is encoded before the video is closed")
    func writesTheLast() async throws {
        // Given
        let sut = video()
        try await sut.write(frame(1, at: 100))
        clock.now = 102
        stage.film.last = frame(2, at: 101)
        
        // When
        try await sut.finish()
        
        // Then
        #expect(stage.encoder.log == ["1@0", "2@90000", "closed@180000"])
    }
    
    @Test("the last change is given again where it was left out, though the window stands still")
    func givesTheLastChange() async throws {
        // Given
        stage.encoder.leavingOut = [2]
        let sut = video()
        try await sut.write(frame(1, at: 100))
        
        // When
        for moment in [101.0, 102, 103] { try await give(2, at: moment, to: sut) }
        
        // Then
        #expect(stage.encoder.log == ["1@0", "left out", "2@180000"])
    }
    
    @Test("one that fell behind its rate fills nothing in, as it goes on or as it ends")
    func fillsNothingIn() async throws {
        // Given
        let sut = video(framesPerSecond: 60)
        try await sut.write(frame(1, at: 100))
        
        // When
        clock.now = 110
        #expect(try await sut.step() == nil)
        clock.now = 120
        try await sut.finish()
        
        // Then
        #expect(stage.encoder.log == ["1@0", "1@900000", "1@1800000", "closed@1800001"])
    }
    
    @Test("nothing is written after a write that failed, and what was before it is closed")
    func closesAfterAFailure() async throws {
        // Given
        let sut = video()
        try await sut.write(frame(1, at: 100))
        stage.encoder.failing = 1
        clock.now = 101
        stage.film.give { reading in reading.frame = self.frame(2, at: 101) }
        await #expect(throws: DigitError.self) { try await sut.step() }
        
        // When
        stage.encoder.failing = nil
        stage.film.last = frame(3, at: 101.5)
        clock.now = 102
        try await sut.finish()
        
        // Then
        #expect(stage.encoder.log == ["1@0", "closed@180000"])
    }
    
    // MARK: - Public
    // MARK: - Private
    private func video(framesPerSecond: Int? = nil) -> WindowVideo {
        stage.add(window: 7, of: 1)
        
        return WindowVideo(
            of: 7,
            from: stage.film,
            to: StubVideoWriter(encoder: stage.encoder, sink: { _ in }),
            framesPerSecond: framesPerSecond,
            server: stage,
            clock: { [clock] in clock.now },
            unlockedSince: 100
        )
    }
    
    private func frame(_ shade: UInt8, at moment: Double) -> Frame {
        Frame(picture: .shaded(shade), moment: moment...moment)
    }
    
    private func give(_ shade: UInt8, at moment: Double, to sut: WindowVideo) async throws {
        clock.now = moment
        stage.film.give { reading in reading.frame = self.frame(shade, at: moment) }
        #expect(try await sut.step() == nil)
    }
    
    /// A picture comes when it does, so the steps go on until it has.
    private func stepUntil(_ shade: UInt8, of sut: WindowVideo) async throws {
        for _ in 0..<1000 where stage.encoder.log.last?.hasPrefix("\(shade)@") != true {
            #expect(try await sut.step() == nil)
            clock.now += 0.001
            try await Task.sleep(for: .milliseconds(1))
        }
    }
}
