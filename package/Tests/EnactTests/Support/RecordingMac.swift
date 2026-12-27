//
//  RecordingMac.swift
//  EnactTests
//
//  Created by JSilver on 12/25/26.
//

@testable import Digit
import Foundation

/// A Mac that performs every operation by writing it down, by the permissions it was given.
/// Each of its windows, those numbered below 10, is 400 by 800 and holds one button, `Save`.
final class RecordingMac: DeviceBackend, @unchecked Sendable {
    // MARK: - Property
    let info = DeviceInfo(kind: .mac, udid: "udid-mac", name: "stub", osVersion: "macOS 27.2", state: .booted)
    let permitted: Set<Permission>
    
    var performed: [any Operator] { lock.withLock { written } }
    
    var dispatchTable: DispatchTable {
        DispatchTable([
            .perform { [self] (operation: InsertTextOperator) in try record(operation, in: operation.window) },
            .perform { [self] (operation: LaunchAppOperator) in
                try record(operation)
                
                return 1
            },
            .perform { [self] (operation: ClickOperator) in try record(operation, in: operation.window) },
            .perform { [self] (operation: PressKeyOperator) in try record(operation, in: operation.window) },
            .perform { [self] (operation: ScreenshotOperator) in
                try refuseMissing(operation.window)
                
                return Data("window \(operation.window ?? 0)".utf8)
            },
            .perform { [self] (operation: DescribeScreenOperator) in
                try refuseMissing(operation.window)
                
                return try Screen(width: 400, height: 800)
            },
            .perform { [self] (operation: DescribeUIOperator) in
                try refuseMissing(operation.window)
                
                return [Element(label: "Save", role: .button, frame: Element.Frame(x: 0, y: 0, width: 80, height: 40))]
            }
        ])
    }
    
    private let lock = NSLock()
    private var written: [any Operator] = []
    
    // MARK: - Initializer
    init(permitted: Set<Permission>) {
        self.permitted = permitted
    }
    
    // MARK: - Public
    func supports(_: Digit.Operation) async throws -> Bool { true }
    
    func missingPermissions(for operation: Digit.Operation) -> [Permission] {
        operation.permissionsOnMac.filter { permission in !permitted.contains(permission) }
    }
    
    // MARK: - Private
    private func record(_ operation: any Operator, in window: Int? = nil) throws {
        try refuseMissing(window)
        
        lock.withLock { written.append(operation) }
    }
    
    private func refuseMissing(_ window: Int?) throws {
        if let window, window >= 10 { throw DigitError.noSuchWindow(window) }
    }
}
