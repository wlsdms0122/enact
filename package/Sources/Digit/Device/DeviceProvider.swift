//
//  DeviceProvider.swift
//  Digit
//
//  Created by JSilver on 12/27/26.
//

import Foundation

/// The devices of one kind. An argument names a device by its udid, or by an alias the kind
/// gives it.
protocol DeviceProvider {
    /// Whether an argument names a device of this kind, as far as that is told without
    /// reading the devices.
    func recognizes(_ udid: String) -> Bool
    
    func backends() throws -> [any DeviceBackend]
    
    /// The device an argument names, nil where it is none of this kind.
    func backend(named udid: String) throws -> (any DeviceBackend)?
    
    /// The udid of the device made, nil where none of this kind can be.
    func create(named name: String, deviceType: String, runtime: String?) throws -> String?
    
    /// The udid of the copy, nil where the argument names no device of this kind.
    func clone(udid: String, named name: String) throws -> String?
    
    /// The udid of the device deleted, nil where the argument names no device of this kind.
    func delete(udid: String) throws -> String?
}
