//
//  TouchOperator+Edge.swift
//  Digit
//
//  Created by JSilver on 12/24/26.
//

import Foundation

extension TouchOperator {
    /// The edge the touch comes from, which its down alone says, and two fingers come
    /// from none.
    func edge(on screen: Screen) -> ScreenEdge? {
        guard phase == .down, secondPoint == nil else { return nil }
        
        return screen.edge(near: point)
    }
}
