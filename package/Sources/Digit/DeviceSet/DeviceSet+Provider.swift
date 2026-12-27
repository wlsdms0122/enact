//
//  DeviceSet+Provider.swift
//  Digit
//
//  Created by JSilver on 12/27/26.
//

import Foundation

extension DeviceSet {
    /// Every kind of device there is, the Mac after the simulators.
    public init() {
        self.init(providers: [SimulatorProvider(), MacProvider()])
    }
}
