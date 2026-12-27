//
//  Hinge+Screen.swift
//  Digit
//
//  Created by JSilver on 12/24/26.
//

import CoreGraphics

extension Hinge {
    /// Whether a screen is the one a device shows at this hinge: the largest it has where it
    /// is unfolded, the smallest where it is folded.
    func shows(on screen: CGSize, of screens: [CGSize]) -> Bool {
        let areas = screens.map { screen in screen.width * screen.height }
        let area = screen.width * screen.height
        
        return switch self {
        case .folded: area == areas.min()
        case .unfolded: area == areas.max()
        }
    }
}
