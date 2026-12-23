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
    
    // Whether this device can do an operation of the table, which the device alone
    // can say of some.
    func supports(_ operation: Operation) async throws -> Bool
}
