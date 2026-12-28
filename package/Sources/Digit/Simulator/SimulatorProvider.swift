//
//  SimulatorProvider.swift
//  Digit
//
//  Created by JSilver on 12/27/26.
//

import FBControlCore
import FBSimulatorControl
import Foundation

/// The simulators, made and ended through `simctl`.
struct SimulatorProvider: DeviceProvider {
    // MARK: - Property
    /// Names the simulator that is booted.
    static let bootedAlias = "booted"
    
    private static let loading = NSLock()
    nonisolated(unsafe) private static var isLoaded = false
    
    private let simctl = Simctl()
    private let simulators: () throws -> [any DeviceBackend]
    
    // MARK: - Initializer
    init(simulators: @escaping () throws -> [any DeviceBackend] = Self.simulatorsOfMac) {
        self.simulators = simulators
    }
    
    // MARK: - Public
    static func loadFrameworks() throws {
        loading.lock()
        defer { loading.unlock() }
        
        guard !isLoaded else { return }
        
        try SimulatorControlFrameworkLoader.essentialFrameworks.loadPrivateFrameworks(nil)
        try SimulatorControlFrameworkLoader.xcodeFrameworks.loadPrivateFrameworks(nil)
        
        isLoaded = true
    }
    
    func recognizes(_ udid: String) -> Bool { udid == Self.bootedAlias }
    
    func backends() throws -> [any DeviceBackend] { try simulators() }
    
    func backend(named udid: String) throws -> (any DeviceBackend)? {
        let backends = try simulators()
        
        guard udid == Self.bootedAlias else { return backends.first { backend in backend.info.udid == udid } }
        
        let booted = backends.filter { backend in backend.info.state == .booted }
        
        guard booted.count == 1 else {
            throw DigitError.ambiguousAlias(alias: Self.bootedAlias, candidates: booted.map(\.info))
        }
        
        return booted[0]
    }
    
    func create(named name: String, deviceType: String, runtime: String?) throws -> String? {
        do {
            return udid(in: try simctl.run(["create", name, deviceType] + (runtime.map { runtime in [runtime] } ?? [])))
        } catch let DigitError.commandFailed(command, message) where message.hasPrefix("Invalid ") {
            let catalog = try SimulatorCatalog(decoding: try simctl.run(["list", "--json"]))
            
            throw catalog.refusal(of: deviceType, on: runtime, asToldBy: message)
                ?? DigitError.commandFailed(command: command, message: message)
        }
    }
    
    func clone(udid: String, named name: String) throws -> String? {
        guard let original = try backend(named: udid)?.info.udid else { return nil }
        
        return self.udid(in: try simctl.run(["clone", original, name]))
    }
    
    func delete(udid: String) throws -> String? {
        guard let deleted = try backend(named: udid)?.info.udid else { return nil }
        
        try simctl.run(["delete", deleted])
        
        return deleted
    }
    
    // MARK: - Private
    /// The udid simctl printed.
    private func udid(in printed: String) -> String {
        printed.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    private static func simulatorsOfMac() throws -> [any DeviceBackend] {
        try loadFrameworks()
        
        let configuration = SimulatorControlConfiguration(deviceSetPath: nil, logger: nil)
        let bootstrap = try SimulatorControlBootstrap(configuration: configuration)
        
        return bootstrap.set.allSimulators.map { SimulatorBackend(simulator: $0) }
    }
}
