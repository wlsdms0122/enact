//
//  ScreenshotOperator.swift
//  Digit
//
//  Created by JSilver on 8/16/26.
//

import Foundation

public struct ScreenshotOperator: WindowedOperator {
    public typealias Result = Data
    
    // MARK: - Property
    public static let operation = Operation.screenshot
    
    public let window: Int?
    public let format: ImageFormat
    
    // MARK: - Initializer
    public init(window: Int? = nil, format: ImageFormat = .png) {
        self.window = window
        self.format = format
    }
    
    // MARK: - Public
    // MARK: - Private
}
