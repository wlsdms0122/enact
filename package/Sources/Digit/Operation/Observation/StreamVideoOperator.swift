//
//  StreamVideoOperator.swift
//  Digit
//
//  Created by JSilver on 11/10/26.
//

import Foundation

public struct StreamVideoOperator: WindowedOperator {
    public typealias Result = VideoStream
    
    // MARK: - Property
    public static let operation = Operation.streamVideo
    
    public let window: Int?
    public let format: VideoFormat
    // Nil sends a frame only when the screen or the window changes, so a still one sends none.
    public let framesPerSecond: Int?
    public let sink: @Sendable (Data) -> Void
    
    // MARK: - Initializer
    public init(
        window: Int? = nil,
        format: VideoFormat = .h264,
        framesPerSecond: Int? = nil,
        sink: @escaping @Sendable (Data) -> Void
    ) throws {
        if let framesPerSecond, framesPerSecond <= 0 {
            throw DigitError.notPositive(field: "frames per second", value: Double(framesPerSecond))
        }
        
        self.window = window
        self.format = format
        self.framesPerSecond = framesPerSecond
        self.sink = sink
    }
    
    // MARK: - Public
    // MARK: - Private
}
