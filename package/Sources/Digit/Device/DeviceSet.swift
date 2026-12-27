//
//  DeviceSet.swift
//  Digit
//
//  Created by JSilver on 8/16/26.
//

import FBControlCore
import FBSimulatorControl
import Foundation

public struct DeviceSet {
    // MARK: - Property
    /// Names the simulator that is booted.
    public static let bootedAlias = "booted"
    /// Names the Mac this runs on.
    public static let macAlias = "mac"
    
    private static let loading = NSLock()
    nonisolated(unsafe) private static var isLoaded = false
    
    private let mac: () throws -> DeviceInfo
    private let simulators: () throws -> [DeviceBackend]
    
    // MARK: - Initializer
    public init() {
        self.init(mac: DeviceInfo.mac, simulators: Self.simulatorsOfMac)
    }
    
    init(mac: @escaping () throws -> DeviceInfo, simulators: @escaping () throws -> [DeviceBackend]) {
        self.mac = mac
        self.simulators = simulators
    }
    
    // MARK: - Public
    public func loadFrameworks() throws {
        Self.loading.lock()
        defer { Self.loading.unlock() }
        
        guard !Self.isLoaded else { return }
        
        try SimulatorControlFrameworkLoader.essentialFrameworks.loadPrivateFrameworks(nil)
        try SimulatorControlFrameworkLoader.xcodeFrameworks.loadPrivateFrameworks(nil)
        
        Self.isLoaded = true
    }
    
    /// Whether an argument names the Mac this runs on, which needs no simulator to be known.
    public func isMac(_ udid: String) -> Bool {
        udid == Self.macAlias || (try? mac().udid) == udid
    }
    
    /// The Mac after the simulators.
    public func devices() throws -> [DeviceInfo] {
        try simulators().map(\.info) + [mac()]
    }
    
    public func resolve(udid: String) throws -> String {
        guard !isMac(udid) else { return try mac().udid }
        
        let devices = try simulators().map(\.info)
        
        return devices[try index(of: udid, among: devices)].udid
    }
    
    public func open(udid: String) throws -> Device {
        guard !isMac(udid) else { return Device(backend: MacBackend(info: try mac())) }
        
        let backends = try simulators()
        let found = try index(of: udid, among: backends.map(\.info))
        
        return Device(backend: backends[found])
    }
    
    /// A new device of a type, on a runtime, the newest the type runs where
    /// none is named, each named as `simctl list devicetypes` and
    /// `simctl list runtimes` name them.
    public func create(named name: String, deviceType: String, runtime: String?) throws -> DeviceInfo {
        let created = try Simctl().run(["create", name, deviceType] + (runtime.map { runtime in [runtime] } ?? []))
        
        return try info(of: created)
    }
    
    public func clone(udid: String, named name: String) throws -> DeviceInfo {
        guard !isMac(udid) else { throw DigitError.notForMac(command: "clone") }
        
        let cloned = try Simctl().run(["clone", try resolve(udid: udid), name])
        
        return try info(of: cloned)
    }
    
    public func delete(udid: String) throws {
        guard !isMac(udid) else { throw DigitError.notForMac(command: "delete") }
        
        _ = try Simctl().run(["delete", try resolve(udid: udid)])
    }
    
    // MARK: - Private
    /// The device simctl printed the udid of.
    private func info(of printed: String) throws -> DeviceInfo {
        let udid = printed.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard let found = try devices().first(where: { device in device.udid == udid }) else {
            throw DigitError.targetNotFound(udid: udid)
        }
        
        return found
    }
    
    private func index(of udid: String, among devices: [DeviceInfo]) throws -> Int {
        guard udid == Self.bootedAlias else {
            guard let found = devices.firstIndex(where: { $0.udid == udid }) else {
                throw DigitError.targetNotFound(udid: udid)
            }
            
            return found
        }
        
        let booted = devices.indices.filter { devices[$0].state == .booted }
        
        guard booted.count == 1 else {
            throw DigitError.ambiguousAlias(
                alias: Self.bootedAlias,
                candidates: booted.map { devices[$0] }
            )
        }
        
        return booted[0]
    }
    
    private static func simulatorsOfMac() throws -> [DeviceBackend] {
        try DeviceSet().loadFrameworks()
        
        let configuration = SimulatorControlConfiguration(deviceSetPath: nil, logger: nil)
        let bootstrap = try SimulatorControlBootstrap(configuration: configuration)
        
        return bootstrap.set.allSimulators.map { SimulatorBackend(simulator: $0) }
    }
}
