//
//  TableBackend.swift
//  DigitTests
//
//  Created by JSilver on 12/25/26.
//

@testable import Digit
import Foundation

/// A device that does what it is given to do.
final class TableBackend: DeviceBackend {
    // MARK: - Property
    let info: DeviceInfo
    let dispatchTable: DispatchTable
    
    // MARK: - Initializer
    init(kind: DeviceKind = .simulator, udid: String = "STUB", implementations: [Implementation]) {
        info = DeviceInfo(kind: kind, udid: udid, name: "stub", osVersion: "stub", state: .booted)
        dispatchTable = DispatchTable(implementations)
    }
    
    // MARK: - Public
    func supports(_: Digit.Operation) async throws -> Bool { true }
    
    // MARK: - Private
}
