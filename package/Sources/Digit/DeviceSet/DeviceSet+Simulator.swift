//
//  DeviceSet+Simulator.swift
//  Digit
//
//  Created by JSilver on 12/27/26.
//

import Foundation

extension DeviceSet {
    /// Names the simulator that is booted.
    public static let bootedAlias = SimulatorProvider.bootedAlias
    
    public func loadFrameworks() throws { try SimulatorProvider.loadFrameworks() }
}
