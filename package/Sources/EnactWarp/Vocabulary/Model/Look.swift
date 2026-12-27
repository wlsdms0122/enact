//
//  Look.swift
//  EnactWarp
//
//  Created by JSilver on 11/13/26.
//

import Digit
import Foundation
import Warp

/// One read of the screen, or of a window of a Mac, the `Enact.Screen` a look returns: its size and
/// every element on it in reading order, each before the elements inside it,
/// with where it sits in the tree. Written down, it is the screen a failure
/// left and the screen a judgment is evaluated against.
package struct Look: Sendable, Equatable, Codable {
    // MARK: - Property
    package let width: Double
    package let height: Double
    package let elements: [Snapshot]
    package let window: WindowSnapshot?
    
    package var value: Warp.Value {
        get throws {
            let fields: [(name: Warp.Name, value: Warp.Value)] = [
                (name: "width", value: .double(width)),
                (name: "height", value: .double(height)),
                (name: "elements", value: .array(try elements.map(Warp.Value.init))),
                (name: "window", value: try window?.value ?? .null)
            ]
            
            return try .holding(fields, named: EnactVocabulary.screenType)
        }
    }
    
    // MARK: - Initializer
    package init(screen: Screen, tree: [Element], window: WindowSnapshot? = nil) {
        self.width = screen.width
        self.height = screen.height
        self.elements = Self.flattened(tree, under: [], in: window)
        self.window = window
    }
    
    // MARK: - Public
    // MARK: - Private
    private static func flattened(_ elements: [Element], under path: [Int], in window: WindowSnapshot?) -> [Snapshot] {
        elements.enumerated().flatMap { index, element in
            [Snapshot(element, at: path + [index], in: window)] + flattened(element.children, under: path + [index], in: window)
        }
    }
}
