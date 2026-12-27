//
//  FoundWindow.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

struct FoundWindow: Sendable {
    /// Where the person's keys go.
    enum Keyboard: String {
        case here = "the window"
        case inSibling = "another window of its application, which is in front"
        case nowhere = "its application, which is in front and has no key window"
        case elsewhere = "another application"
        /// No window is found then.
        case locked = "the login window, the Mac being locked"
    }
    
    // MARK: - Property
    let number: Int
    let process: Int32
    let title: String?
    let frame: Element.Frame
    let isMinimized: Bool
    let isShown: Bool
    // Whether it is the key window of its application, in front or not.
    let isKey: Bool
    let keyboard: Keyboard
    let elements: @Sendable () throws -> [AccessibilityNode]
    let hasSheet: @Sendable () throws -> Bool
    
    var target: WindowTarget {
        WindowTarget(process: process, window: number, origin: Point(x: frame.x, y: frame.y))
    }
    
    // MARK: - Initializer
    // MARK: - Public
    func screen() throws -> Screen {
        try Screen(width: frame.width, height: frame.height)
    }
    
    /// The elements at a point of the window, the one that answers there last. What is drawn
    /// over the window can answer at a point off it.
    func elements(at point: Point) throws -> [AccessibilityNode] {
        HitTest(try elements(), in: frame).elements(at: Point(x: frame.x + point.x, y: frame.y + point.y))
    }
    
    func refuseOutside(_ point: Point) throws {
        let size = try screen()
        
        guard size.contains(point) else { throw DigitError.offWindow(point, window: number, size: size) }
    }
    
    // MARK: - Private
}
