//
//  DeviceSet.swift
//  Digit
//
//  Created by JSilver on 8/16/26.
//

import Foundation

/// The devices of every kind there is.
public struct DeviceSet {
    // MARK: - Property
    let providers: [any DeviceProvider]
    
    // MARK: - Initializer
    /// The devices are listed in the order of their kinds.
    init(providers: [any DeviceProvider]) {
        self.providers = providers
    }
    
    // MARK: - Public
    public func devices() throws -> [DeviceInfo] {
        try providers.flatMap { provider in try provider.backends().map(\.info) }
    }
    
    public func resolve(udid: String) throws -> String {
        try backend(named: udid).info.udid
    }
    
    public func open(udid: String) throws -> Device {
        Device(backend: try backend(named: udid))
    }
    
    /// A new device of a type, on a runtime, the newest the type runs where
    /// none is named, each named as `simctl list devicetypes` and
    /// `simctl list runtimes` name them.
    public func create(named name: String, deviceType: String, runtime: String?) throws -> DeviceInfo {
        for provider in providers {
            if let created = try provider.create(named: name, deviceType: deviceType, runtime: runtime) {
                return try info(of: created)
            }
        }
        
        throw DigitError.noSuchOption(field: "device type", value: deviceType, available: [])
    }
    
    public func clone(udid: String, named name: String) throws -> DeviceInfo {
        try info(of: answer(for: udid) { provider in try provider.clone(udid: udid, named: name) })
    }
    
    public func delete(udid: String) throws {
        _ = try answer(for: udid) { provider in try provider.delete(udid: udid) }
    }
    
    // MARK: - Private
    private func backend(named udid: String) throws -> any DeviceBackend {
        try answer(for: udid) { provider in try provider.backend(named: udid) }
    }
    
    private func info(of udid: String) throws -> DeviceInfo {
        guard let found = try devices().first(where: { device in device.udid == udid }) else {
            throw DigitError.targetNotFound(udid: udid)
        }
        
        return found
    }
    
    /// What the kind that has the device an argument names answers. Where a kind recognizes
    /// the argument no other is asked, so the devices of the others are not read.
    private func answer<Answer>(
        for udid: String,
        asking ask: (any DeviceProvider) throws -> Answer?
    ) throws -> Answer {
        let recognizing = providers.first { provider in provider.recognizes(udid) }
        
        for provider in recognizing.map({ provider in [provider] }) ?? providers {
            if let answer = try ask(provider) { return answer }
        }
        
        throw DigitError.targetNotFound(udid: udid)
    }
}
