//
//  SimulatorHIDEdge+ScreenEdge.swift
//  Digit
//
//  Created by JSilver on 12/23/26.
//

import FBSimulatorControl

extension SimulatorHIDEdge {
    init(_ edge: ScreenEdge?) {
        switch edge {
        case .top:
            self = .top
        
        case .left:
            self = .left
        
        case .bottom:
            self = .bottom
        
        case .right:
            self = .right
        
        case nil:
            self = .none
        }
    }
}
