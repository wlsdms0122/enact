//
//  MacProvider.swift
//  Digit
//
//  Created by JSilver on 12/27/26.
//

import Foundation

/// The Mac this runs on, which nobody makes or ends.
struct MacProvider: DeviceProvider {
    // MARK: - Property
    /// Names the Mac this runs on.
    static let alias = "mac"
    
    private let mac: () throws -> DeviceInfo
    
    // MARK: - Initializer
    init(mac: @escaping () throws -> DeviceInfo = DeviceInfo.mac) {
        self.mac = mac
    }
    
    // MARK: - Public
    func recognizes(_ udid: String) -> Bool {
        udid == Self.alias || (try? mac().udid) == udid
    }
    
    func backends() throws -> [any DeviceBackend] { [MacBackend(info: try mac())] }
    
    func backend(named udid: String) throws -> (any DeviceBackend)? {
        guard recognizes(udid) else { return nil }
        
        return MacBackend(info: try mac())
    }
    
    func create(named _: String, deviceType _: String, runtime _: String?) throws -> String? { nil }
    
    func clone(udid: String, named _: String) throws -> String? {
        guard recognizes(udid) else { return nil }
        
        throw DigitError.notForMac(command: "clone")
    }
    
    func delete(udid: String) throws -> String? {
        guard recognizes(udid) else { return nil }
        
        throw DigitError.notForMac(command: "delete")
    }
    
    // MARK: - Private
}
