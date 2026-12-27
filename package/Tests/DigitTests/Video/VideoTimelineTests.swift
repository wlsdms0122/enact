//
//  VideoTimelineTests.swift
//  DigitTests
//
//  Created by JSilver on 12/26/26.
//

@testable import Digit
import Foundation
import Testing

@Suite("Where each picture stands in a video is worked out from the moments alone")
struct VideoTimelineTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("the first frame stands at 0, and one is added only where the picture is another")
    func addsWhatChanged() {
        // Given
        var sut = VideoTimeline()
        
        // When
        let frames = [(1, 100.0), (1, 100.5), (2, 101), (2, 101.5), (1, 102)].flatMap { shade, moment in
            sut.take(Self.frame(shade, at: moment))
        }
        
        // Then
        #expect(Self.told(frames) == ["1@0", "2@90000", "1@180000"])
    }
    
    @Test("a video lasts until it is stopped, and its last frame a tick at least")
    func lastsUntilItEnds() {
        // Given
        var sut = VideoTimeline()
        _ = sut.take(Self.frame(1, at: 100))
        
        // When / Then
        #expect(sut.end(at: 110) == 900_000)
        #expect(sut.end(at: 100) == 1)
        #expect(sut.pass(to: 110).isEmpty)
    }
    
    @Test("a frame that can be of a moment before the last is left out, whichever way it came")
    func keepsTheOrder() {
        // Given
        var sut = VideoTimeline()
        _ = sut.take(Self.frame(1, at: 100))
        
        // When
        let picture = sut.take(Frame(picture: .shaded(2), moment: 100.1...100.2))
        let overlapped = sut.take(Self.frame(3, at: 100.15))
        let stale = sut.take(Frame(picture: .shaded(4), moment: 100.05...100.3))
        let next = sut.take(Self.frame(5, at: 100.2 + 1.0 / 60))
        
        // Then
        #expect(Self.told(picture) == ["2@18000"])
        #expect(overlapped.isEmpty)
        #expect(stale.isEmpty)
        #expect(Self.told(next) == ["5@19500"])
    }
    
    @Test("a picture that is the same moves the order on")
    func theSamePictureCounts() {
        // Given
        var sut = VideoTimeline()
        _ = sut.take(Self.frame(1, at: 100))
        _ = sut.take(Self.frame(1, at: 101))
        
        // When / Then
        #expect(sut.take(Self.frame(2, at: 100.5)).isEmpty)
    }
    
    @Test("no two frames stand at one tick, and a picture left out for that is given with the next")
    func neverTwiceAtATick() {
        // Given
        var sut = VideoTimeline()
        _ = sut.take(Self.frame(1, at: 100))
        
        // When / Then
        #expect(sut.take(Self.frame(2, at: 100.000_001)).isEmpty)
        #expect(Self.told(sut.take(Self.frame(2, at: 100.5))) == ["2@45000"])
    }
    
    @Test("a picture that was left out is due again, though it does not change, until it is in")
    func givesAgainWhatWasLeftOut() {
        // Given
        var sut = VideoTimeline()
        _ = sut.take(Self.frame(1, at: 100))
        _ = sut.take(Self.frame(2, at: 101))
        sut.leaveOut()
        
        // When
        let still = sut.pass(to: 102)
        sut.leaveOut()
        let same = sut.take(Self.frame(2, at: 103))
        
        // Then
        #expect(Self.told(still) == ["2@180000"])
        #expect(Self.told(same) == ["2@270000"])
        #expect(sut.pass(to: 104).isEmpty)
    }
    
    @Test("at a rate a frame whose time has passed is left out, and the one of now is given", arguments: [1, 7, 30, 60, 1000])
    func skipsWhatIsLate(_ rate: Int) {
        // Given
        var sut = VideoTimeline(framesPerSecond: rate)
        _ = sut.take(Self.frame(1, at: 100))
        
        // When
        let late = sut.pass(to: 110)
        let next = (1...rate).flatMap { index in sut.pass(to: 110 + Double(index) / Double(rate)) }
        
        // Then
        #expect(Self.told(late) == ["1@900000"])
        #expect(next.map(\.tick) == (1...rate).map { index in (10 * rate + index) * 90_000 / rate })
    }
    
    @Test("at a rate there is that many a second, the last again where nothing changed")
    func givesARate() {
        // Given
        var sut = VideoTimeline(framesPerSecond: 4)
        
        // When
        let first = sut.take(Self.frame(1, at: 100))
        let still = [100.25, 100.4, 100.5].flatMap { moment in sut.pass(to: moment) }
        // Due at 100.75 with the picture before it, and at 101 with this one.
        let changed = sut.take(Self.frame(2, at: 100.9))
        let after = sut.pass(to: 101)
        
        // Then
        #expect(Self.told(first) == ["1@0"])
        #expect(Self.told(still) == ["1@22500", "1@45000"])
        #expect(Self.told(changed) == ["1@67500"])
        #expect(Self.told(after) == ["2@90000"])
    }
    
    @Test("at a rate a picture of the moment a frame is due is the one it shows")
    func showsWhatIsDue() {
        // Given
        var sut = VideoTimeline(framesPerSecond: 2)
        _ = sut.take(Self.frame(1, at: 100))
        
        // When / Then
        #expect(Self.told(sut.take(Self.frame(2, at: 100.5))) == ["2@45000"])
    }
    
    // MARK: - Public
    // MARK: - Private
    private static func frame(_ shade: UInt8, at moment: Double) -> Frame {
        Frame(picture: .shaded(shade), moment: moment...moment)
    }
    
    private static func told(_ frames: [VideoFrame]) -> [String] {
        frames.map { frame in "\(frame.picture.shade)@\(frame.tick)" }
    }
}
