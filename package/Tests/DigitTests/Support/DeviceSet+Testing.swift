//
//  DeviceSet+Testing.swift
//  DigitTests
//
//  Created by JSilver on 12/27/26.
//

@testable import Digit
import Foundation

extension DeviceSet {
    /// The kinds as they ship, over the devices given.
    init(mac: @escaping () throws -> DeviceInfo, simulators: @escaping () throws -> [any DeviceBackend]) {
        self.init(providers: [SimulatorProvider(simulators: simulators), MacProvider(mac: mac)])
    }
}
