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
        case isShown = "shown"
        case isKeyWindow = "keyWindow"
    }
    
    // MARK: - Property
    public let number: Int
    public let bundleID: String?
    public let title: String?
    // From the top left of the Mac's main display.
    public let frame: Element.Frame
    public let isMinimized: Bool
    // Whether it is on a display's current Space, what covers it aside.
    public let isShown: Bool
    // Whether its application sends the keys it is given to it, which are the person's only
    // while the application is in front.
    public let isKeyWindow: Bool
    
    // MARK: - Initializer
    // MARK: - Public
    // MARK: - Private
}
