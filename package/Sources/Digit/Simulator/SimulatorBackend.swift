//
//  SimulatorBackend.swift
//  Digit
//
//  Created by JSilver on 8/16/26.
//

import FBControlCore
import FBSimulatorControl
import Foundation

final class SimulatorBackend: DeviceBackend {
    // MARK: - Property
    private static let hingeOperations: Set<Operation> = [.setHinge, .hingeAngle, .setHingeAngle]
    
    var info: DeviceInfo { DeviceInfo(simulator) }
    
    var dispatchTable: DispatchTable {
        DispatchTable(
            SimulatorLifecycle(simulator: simulator).implementations
                + SimulatorApplication(simulator: simulator).implementations
                + SimulatorObservation(simulator: simulator).implementations
                + SimulatorInput(simulator: simulator).implementations
                + SimulatorEnvironment(simulator: simulator).implementations
                + SimulatorPasteboard(simulator: simulator).implementations
        )
    }
    
    private let simulator: Simulator
    
    // MARK: - Initializer
    init(simulator: Simulator) {
        self.simulator = simulator
    }
    
    // MARK: - Public
    func supports(_ operation: Operation) async throws -> Bool {
        // Only a booted device tells whether it folds.
        guard Self.hingeOperations.contains(operation), info.state == .booted else { return true }
        
        return try await simulator.capabilities().hingeAngle
    }
    
    // MARK: - Private
}
