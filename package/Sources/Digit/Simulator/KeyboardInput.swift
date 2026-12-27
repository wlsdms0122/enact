//
//  KeyboardInput.swift
//  Digit
//
//  Created by JSilver on 12/23/26.
//

import FBSimulatorControl
import Foundation

/// Where one connection to a device presses keys. An application follows the language of an
/// attached keyboard alone, and an attached keyboard keeps the software keyboard away, so
/// one is attached only where the connection connected the hardware keyboard. The keys of
/// one that did not are sent as events of no keyboard.
///
/// The device takes the hardware keyboard for disconnected once a keyboard is detached. So
/// the keyboard is attached with the first input after it is connected, and a connection
/// that connects it and ends leaves the device as it was told.
actor KeyboardInput {
    typealias Attach = @Sendable () async throws -> (any AttachedKeyboard)?
    
    // MARK: - Property
    // How long an application is given to see a key the device has taken.
    private static let drain: Duration = .milliseconds(80)
    // How long after a key or a keyboard an application may drop a change of language.
    private static let rest: Duration = .milliseconds(500)
    
    private let attach: Attach
    private let deliver: HeldInput.Send
    
    private var isConnected = false
    // One attachment at a time, which all that need the keyboard meanwhile wait for: a
    // second would leave the first to be dropped, and the device takes that for its
    // hardware keyboard gone.
    private var attaching: Task<Void, any Error>?
    private var attached: (any AttachedKeyboard)?
    private var down: Set<UInt32> = []
    private var lastChange: ContinuousClock.Instant?
    
    // MARK: - Initializer
    /// `attach` gives nil where the device takes no keyboard, and `deliver` sends an event of
    /// none.
    init(attach: @escaping Attach, deliver: @escaping HeldInput.Send) {
        self.attach = attach
        self.deliver = deliver
    }
    
    // MARK: - Public
    /// Comes once the keys that are down are let go of. The device is told first, so one that
    /// refuses leaves the keyboard as it was, and a keyboard connected again stays attached.
    func set(_ keyboard: HardwareKeyboard, telling tell: @Sendable (HardwareKeyboard) throws -> Void) throws {
        try tell(keyboard)
        
        switch keyboard {
        case .connected:
            isConnected = true
        
        case .disconnected:
            isConnected = false
            down = []
            
            detach()
        }
    }
    
    /// Attaches the keyboard where it is connected and none is there.
    func prepare() async throws {
        guard isConnected, attached?.isAttached != true else { return }
        
        if attaching == nil {
            attaching = Task { try await attachKeyboard() }
        }
        
        try await attaching?.value
        try Task.checkCancellation()
    }
    
    /// A key goes up where it went down.
    func send(_ event: SimulatorHIDEvent, _ drain: SimulatorHIDDrain) async throws {
        guard case let .keyboard(direction, key) = event else { return try await deliver(event, drain) }
        
        defer { lastChange = .now }
        
        guard let attached, direction == .down || down.contains(key) else {
            // It went up with the keyboard it was down on.
            if direction == .up, down.remove(key) != nil { return }
            
            return try await deliver(event, drain)
        }
        
        if direction == .down { down.insert(key) } else { down.remove(key) }
        
        do {
            try await attached.send(KeyboardReport(keys: down))
        } catch {
            detach()
            
            if direction == .down { throw error }
        }
        
        if drain == .perEvent { try await Task.sleep(for: Self.drain) }
    }
    
    /// Waits until the application would take a change of language. It may drop one it is
    /// told before the keyboard is attached.
    func settle() async throws {
        try await prepare()
        
        guard let lastChange else { return }
        
        try await Task.sleep(until: lastChange + Self.rest)
    }
    
    // MARK: - Private
    /// A keyboard disconnected while it was attached is detached again. A keyboard the device
    /// dropped let go of its keys, and the next one is given those still held.
    private func attachKeyboard() async throws {
        defer { attaching = nil }
        
        let keyboard = try await attach()
        
        guard isConnected else {
            keyboard?.detach()
            
            return
        }
        
        attached = keyboard
        lastChange = .now
        
        if !down.isEmpty { try await keyboard?.send(KeyboardReport(keys: down)) }
    }
    
    private func detach() {
        attached?.detach()
        attached = nil
    }
}
