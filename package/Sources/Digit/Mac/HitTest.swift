//
//  HitTest.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

/// Which elements hold a point of a window: those whose frame holds it, as does the frame of
/// everything they are inside, up to the window or to what macOS draws over it.
struct HitTest {
    // MARK: - Property
    /// What macOS draws in a window of its own. It is given inside the element that opened
    /// it, whose frame does not bound it, and covers what is under it. The frame of a menu
    /// that is behind can be empty and far off while those of its items are right.
    private static let overlays: Set<String> = ["AXDrawer", "AXMenu", "AXPopover", "AXSheet"]
    
    private let elements: [AccessibilityNode]
    private let frame: Element.Frame
    
    // MARK: - Initializer
    init(_ elements: [AccessibilityNode], in frame: Element.Frame) {
        self.elements = elements
        self.frame = frame
    }
    
    // MARK: - Public
    /// In reading order, each before the ones inside it. The point is from the top left of
    /// the main display, as the frames are.
    func elements(at point: Point) -> [AccessibilityNode] {
        for overlay in overlays(among: elements).reversed() {
            let inside = self.elements(at: point, among: overlay.children)
            
            if !inside.isEmpty || holds(overlay.frame, point) { return [overlay] + inside }
        }
        
        return holds(frame, point) ? elements(at: point, among: elements) : []
    }
    
    // MARK: - Private
    private func overlays(among elements: [AccessibilityNode]) -> [AccessibilityNode] {
        elements.flatMap { element in
            (element.role.map(Self.overlays.contains) == true ? [element] : []) + overlays(among: element.children)
        }
    }
    
    private func elements(at point: Point, among elements: [AccessibilityNode]) -> [AccessibilityNode] {
        elements.flatMap { element in
            holds(element.frame, point) ? [element] + self.elements(at: point, among: element.children) : []
        }
    }
    
    private func holds(_ frame: Element.Frame?, _ point: Point) -> Bool {
        guard let frame else { return false }
        
        return point.x >= frame.x && point.x < frame.x + frame.width
            && point.y >= frame.y && point.y < frame.y + frame.height
    }
}
