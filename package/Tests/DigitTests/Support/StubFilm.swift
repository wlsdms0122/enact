//
//  StubFilm.swift
//  DigitTests
//
//  Created by JSilver on 12/26/26.
//

import CoreVideo
@testable import Digit
import Foundation

/// A film of what a test puts in it.
final class StubFilm: WindowFilm, @unchecked Sendable {
    // MARK: - Property
    var size: VideoSize { lock.withLock { fitted } }
    var hasBegun: Bool { lock.withLock { begun } }
    var hasEnded: Bool { lock.withLock { ended } }
    // How many pictures were asked for by themselves.
    var pictures: Int { lock.withLock { asked } }
    
    // The shade of a picture asked for by itself, nil where macOS gives none.
    var shade: UInt8? = 1
    var beginning: DigitError?
    // What comes as the capture is ended, which is still to be read then.
    var last: Frame?
    
    private let lock = NSLock()
    private var fitted = VideoSize(width: 4, height: 2)
    private var reading = FilmReading()
    private var begun = false
    private var ended = false
    private var asked = 0
    
    // MARK: - Initializer
    // MARK: - Public
    func fit(_ size: VideoSize) { lock.withLock { fitted = size } }
    
    func give(_ change: (inout FilmReading) -> Void) { lock.withLock { change(&reading) } }
    
    func picture() async throws -> Picture {
        lock.withLock { asked += 1 }
        
        guard let shade else { throw DigitError.unreadableOutput(of: "the picture", reason: "stub") }
        
        return .shaded(shade)
    }
    
    func begin() async throws {
        if let beginning { throw beginning }
        
        lock.withLock { begun = true }
    }
    
    func read() -> FilmReading {
        lock.withLock {
            defer { reading.frame = nil }
            
            return reading
        }
    }
    
    func end() async {
        lock.withLock {
            ended = true
            reading.frame = last ?? reading.frame
            last = nil
        }
    }
    
    // MARK: - Private
}
