//
//  AttachedKeyboard.swift
//  Digit
//
//  Created by JSilver on 12/23/26.
//

/// A keyboard attached to a device, until it is detached or the device drops it.
protocol AttachedKeyboard: Sendable {
    var isAttached: Bool { get }
    
    // Returns once the device has taken the report.
    func send(_ report: KeyboardReport) async throws
    func detach()
}
