//
//  WindowSnapshot.swift
//  EnactWarp
//
//  Created by JSilver on 12/25/26.
//

import Digit
import Foundation
import Warp

// A window of a Mac as it was when the windows were read, the `Enact.Window` a scenario
// holds. A verb given one goes by its number.
package struct WindowSnapshot: Sendable, Equatable, Codable {
    private enum CodingKeys: String, CodingKey {
        case number
        case bundleID = "bundle_id"
        case title
        case frame
        case isMinimized = "minimized"
    }
    
    // MARK: - Property
    package let number: Int
    package let bundleID: String?
    package let title: String?
    package let frame: Element.Frame
    package let isMinimized: Bool
    
    package var value: Warp.Value {
        get throws {
            let fields: [(name: Warp.Name, value: Warp.Value)] = [
                (name: "number", value: .int(number)),
                (name: "bundle_id", value: .text(bundleID)),
                (name: "title", value: .text(title)),
                (name: "frame", value: try Warp.Value(frame)),
                (name: "minimized", value: .bool(isMinimized))
            ]
            
            return try .holding(fields, named: EnactVocabulary.windowType)
        }
    }
    
    // MARK: - Initializer
    package init(_ window: Digit.Window) {
        self.number = window.number
        self.bundleID = window.bundleID
        self.title = window.title
        self.frame = window.frame
        self.isMinimized = window.isMinimized
    }
    
    package init(_ value: Warp.Value) throws {
        guard case let .struct(held) = value,
            case let .int(number) = held["number"],
            case let .bool(isMinimized) = held["minimized"],
            let frame = held["frame"]
        else {
            throw RunRefused("\(value) is not an \(EnactVocabulary.windowType)")
        }
        
        self.number = number
        self.bundleID = try held["bundle_id"]?.optionalText()
        self.title = try held["title"]?.optionalText()
        self.frame = try Element.Frame(frame)
        self.isMinimized = isMinimized
    }
    
    // MARK: - Public
    // MARK: - Private
}
