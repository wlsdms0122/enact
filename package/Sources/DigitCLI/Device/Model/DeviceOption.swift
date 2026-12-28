//
//  DeviceOption.swift
//  DigitCLI
//
//  Created by JSilver on 8/16/26.
//

import ArgumentParser
import Digit
import Foundation

package struct DeviceOption: ParsableArguments, Sendable {
    // MARK: - Property
    @Option(name: .customLong("udid"), help: "the device: its udid, booted for the simulator that is, or mac for this Mac")
    package var udid: String
    
    // MARK: - Initializer
    package init() {}
    
    // MARK: - Public
    package func device() throws -> Device {
        try DeviceSet().open(udid: udid)
    }
    
    package func becomeResponsible() async throws {
        try await Self.becomeResponsible(for: udid)
    }
    
    /// Where the argument names the Mac, has macOS look at the permissions of this program
    /// and not at those of the one that started it. It can start the program again, so it
    /// comes before anything is read from standard input.
    package static func becomeResponsible(for udid: String) async throws {
        guard DeviceSet().isMac(udid) else { return }
        
        try await ResponsibleProcess().become()
    }
    
    // MARK: - Private
}
