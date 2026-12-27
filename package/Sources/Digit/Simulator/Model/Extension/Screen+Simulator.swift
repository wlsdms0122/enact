//
//  Screen+Simulator.swift
//  Digit
//
//  Created by JSilver on 12/24/26.
//

import FBSimulatorControl
import Foundation

extension Screen {
    /// The screen a simulator shows, as it is turned.
    init(of simulator: Simulator) async throws {
        let size = try await simulator.displays.configuration().activeGeometry().pointSize
        
        try self.init(width: size.width, height: size.height)
    }
}
