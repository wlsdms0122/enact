//
//  Element.Frame+Rect.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import CoreGraphics

extension Element.Frame {
    init(_ rect: CGRect) {
        self.init(x: rect.minX, y: rect.minY, width: rect.width, height: rect.height)
    }
}
