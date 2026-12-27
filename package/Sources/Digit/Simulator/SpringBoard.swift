//
//  SpringBoard.swift
//  Digit
//
//  Created by JSilver on 12/24/26.
//

import FBSimulatorControl
import Foundation

/// The process that draws the home screen of a simulator, and where what it draws stands.
struct SpringBoard {
    // MARK: - Property
    private let simulator: Simulator
    
    // MARK: - Initializer
    init(simulator: Simulator) {
        self.simulator = simulator
    }
    
    // MARK: - Public
    func process() async throws -> Int64? {
        let launchctl = SimulatorLaunchCtlCommands(simulator: simulator)
        let services = try await launchctl.serviceNamesAndProcessIdentifiers(
            matching: try NSRegularExpression(pattern: "com\\.apple\\.SpringBoard")
        )
        
        return services["com.apple.SpringBoard"].map(Int64.init)
    }
    
    /// What puts its frames on the screen as it is turned, nil where the screen is
    /// upright and they are there already.
    func frames() async throws -> SpringBoardFrames? {
        let geometry = try await simulator.displays.configuration().activeGeometry()
        
        guard geometry.rotation != .upright, let process = try await process() else { return nil }
        
        return SpringBoardFrames(
            process: process,
            rotation: geometry.rotation,
            upright: geometry.unrotatedPointSize
        )
    }
    
    // MARK: - Private
}
