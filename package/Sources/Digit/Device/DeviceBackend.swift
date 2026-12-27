//
//  DeviceBackend.swift
//  Digit
//
//  Created by JSilver on 8/16/26.
//

import Foundation

protocol DeviceBackend: AnyObject {
    var info: DeviceInfo { get }
    var dispatchTable: DispatchTable { get }
    
    /// Whether this device can do an operation of the table, which the device alone
    /// can say of some.
    func supports(_ operation: Operation) async throws -> Bool
    
    /// Whether this device allows this program a thing now.
    func isGranted(_ permission: Permission) -> Bool
    
    /// Has the person at the device asked to allow it, without waiting for the answer.
    func request(_ permission: Permission)
    
    /// The permissions an operation needs and this program does not have now.
    func missingPermissions(for operation: Operation) -> [Permission]
}

extension DeviceBackend {
    func isGranted(_: Permission) -> Bool { true }
    
    func request(_: Permission) {}
    
    func missingPermissions(for _: Operation) -> [Permission] { [] }
}
