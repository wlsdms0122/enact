//
//  VideoTimeline.swift
//  Digit
//
//  Created by JSilver on 12/26/26.
//

import Foundation

/// Where each picture stands in a video, worked out from the moments alone. The first frame
/// stands at 0, and each after it at a later tick.
struct VideoTimeline {
    // MARK: - Property
    /// Nil has a frame each time the picture is another.
    private let framesPerSecond: Int?
    
    private var began = 0.0
    private var last: Frame?
    private var tick = -1
    /// Whether the last picture is still to be in the video.
    private var isMissing = false
    
    // MARK: - Initializer
    init(framesPerSecond: Int? = nil) {
        self.framesPerSecond = framesPerSecond
    }
    
    // MARK: - Public
    /// The frames that are due once this one is taken. One that can be of a moment before the
    /// last taken is left out.
    mutating func take(_ frame: Frame) -> [VideoFrame] {
        guard let last else {
            began = frame.moment.upperBound
            self.last = frame
            
            return place(frame.picture, at: 0)
        }
        
        guard frame.moment.lowerBound >= last.moment.upperBound else { return [] }
        
        let moment = ticks(to: frame.moment.upperBound)
        
        guard framesPerSecond == nil else {
            // The frame due before this one shows the one before it.
            let due = place(last.picture, at: slot(at: moment - 1))
            self.last = frame
            
            return due + place(frame.picture, at: slot(at: moment))
        }
        
        guard isMissing || !frame.picture.isSame(as: last.picture) else {
            self.last = Frame(picture: last.picture, moment: frame.moment)
            
            return []
        }
        
        let placed = place(frame.picture, at: moment)
        
        if !placed.isEmpty { self.last = frame }
        
        return placed
    }
    
    /// The frame that is due at the moment with no other picture: at a rate the one of that
    /// moment and none of those that were due before it, else the last where it is missing.
    mutating func pass(to moment: Double) -> [VideoFrame] {
        guard let last, framesPerSecond != nil || isMissing else { return [] }
        
        return place(last.picture, at: slot(at: ticks(to: moment)))
    }
    
    /// Has the frame given last count as not given.
    mutating func leaveOut() { isMissing = true }
    
    /// Where a video that ends at the moment ends. Its last frame is shown for a tick at least.
    func end(at moment: Double) -> Int {
        max(ticks(to: moment), tick + 1)
    }
    
    // MARK: - Private
    /// Where the last frame due by the tick stands, which without a rate is there.
    private func slot(at tick: Int) -> Int {
        guard let framesPerSecond, tick >= 0 else { return tick }
        
        // The first place past the tick, less one. A place is rounded down to its tick.
        let next = ((tick + 1) * framesPerSecond + VideoFrame.ticksPerSecond - 1) / VideoFrame.ticksPerSecond
        
        return (next - 1) * VideoFrame.ticksPerSecond / framesPerSecond
    }
    
    private mutating func place(_ picture: Picture, at tick: Int) -> [VideoFrame] {
        guard tick > self.tick else { return [] }
        
        self.tick = tick
        isMissing = false
        
        return [VideoFrame(picture: picture, tick: tick)]
    }
    
    private func ticks(to moment: Double) -> Int {
        Int(((moment - began) * Double(VideoFrame.ticksPerSecond)).rounded())
    }
}
