//
//  Element.Frame+Reading.swift
//  Digit
//
//  Created by JSilver on 12/24/26.
//

import Foundation

extension Element.Frame {
    /// The frame of an element the screen shows nowhere.
    static let nowhere = Element.Frame(x: 0, y: 0, width: 0, height: 0)
    
    /// A frame as accessibility gives it, nil where any of it is missing or not finite, as
    /// that of an element off the screen can be.
    static func read(x: Double?, y: Double?, width: Double?, height: Double?) -> Element.Frame? {
        guard let x, let y, let width, let height,
            [x, y, width, height].allSatisfy(\.isFinite)
        else {
            return nil
        }
        
        return Element.Frame(x: x, y: y, width: width, height: height)
    }
}
