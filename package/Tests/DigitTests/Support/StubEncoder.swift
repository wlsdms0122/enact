//
//  StubEncoder.swift
//  DigitTests
//
//  Created by JSilver on 12/26/26.
//

@testable import Digit
import Foundation

/// An encoder that encodes nothing. It keeps what its writers are given, and a stream gives
/// out the shade of each frame.
final class StubEncoder: VideoEncoder, @unchecked Sendable {
    // MARK: - Property
    // What each frame shows and where it stands, then how the video ended.
    var log: [String] { lock.withLock { lines } }
    var sizes: [VideoSize] { lock.withLock { made } }
    
    var widest = Int.max
    var refusal: DigitError?
    // The frame, counted from 0, whose write fails.
    var failing: Int?
    var closing: DigitError?
    // The shades that are left out, each once.
    var leavingOut: Set<UInt8> = []
    // How long a write takes.
    var delay: Duration?
    // Has a stream be the one macOS's encoder is given, with this in the encoder's place.
    var frames: StubFrameEncoder?
    // Told of each line as it is logged.
    var watch: @Sendable (String) -> Void = { _ in }
    
    private let lock = NSLock()
    private var lines: [String] = []
    private var made: [VideoSize] = []
    
    // MARK: - Initializer
    // MARK: - Public
    func note(_ line: String) {
        lock.withLock { lines.append(line) }
        watch(line)
    }
    
    func encodes(_ size: VideoSize) -> Bool { size.width <= widest }
    
    func file(at path: String, of size: VideoSize) throws -> any VideoWriter {
        try writer(of: size) { _ in }
    }
    
    func stream(
        as format: VideoFormat,
        of size: VideoSize,
        to sink: @escaping @Sendable (Data) -> Void
    ) throws -> any VideoWriter {
        guard let frames else { return try writer(of: size, giving: sink) }
        
        return try VideoStreamWriter(format: format, size: size, encoder: frames, sink: sink)
    }
    
    // MARK: - Private
    private func writer(of size: VideoSize, giving sink: @escaping @Sendable (Data) -> Void) throws -> any VideoWriter {
        if let refusal { throw refusal }
        
        lock.withLock { made.append(size) }
        
        return StubVideoWriter(encoder: self, sink: sink)
    }
}
