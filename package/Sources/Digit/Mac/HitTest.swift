//
//  HitTest.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

// Which elements hold a point: those whose frame holds it, as does the frame of every
// element they are inside.
struct HitTest {
    // MARK: - Property
    private let elements: [AccessibilityNode]
    
    // MARK: - Initializer
    init(_ elements: [AccessibilityNode]) {
        self.elements = elements
    }
    
    // MARK: - Public
    // In reading order, each before the ones inside it. The point is from the top left of
    // the main display, as the frames are.
    func elements(at point: Point) -> [AccessibilityNode] {
        elements(at: point, among: elements)
    }
    
    // MARK: - Private
    private func elements(at point: Point, among elements: [AccessibilityNode]) -> [AccessibilityNode] {
        elements.flatMap { element -> [AccessibilityNode] in
            guard let frame = element.frame,
                point.x >= frame.x, point.x < frame.x + frame.width,
                point.y >= frame.y, point.y < frame.y + frame.height
            else {
                return []
            }
            
            return [element] + self.elements(at: point, among: element.children)
        }
    }
}
