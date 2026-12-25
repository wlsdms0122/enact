//
//  Window.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

public struct Window: Sendable, Equatable, Encodable {
    private enum CodingKeys: String, CodingKey {
        case number = "window"
        case bundleID
        case title
        case frame
        case isMinimized = "minimized"
    }
    
    // MARK: - Property
    public let number: Int
    public let bundleID: String?
    public let title: String?
    // From the top left of the Mac's main display.
    public let frame: Element.Frame
    public let isMinimized: Bool
    
    // MARK: - Initializer
    // MARK: - Public
    // MARK: - Private
}
