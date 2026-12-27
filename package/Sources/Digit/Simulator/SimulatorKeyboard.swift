//
//  SimulatorKeyboard.swift
//  Digit
//
//  Created by JSilver on 12/23/26.
//

import CoreSimulator
import FBSimulatorControl
import Foundation
import os
import XPC

/// A keyboard made inside a simulator by its universal HID service, over an XPC connection
/// the keyboard lives as long as. CoreDevice presses keys the same way. None of it is a
/// contract, so a toolchain that changes the service or its messages is answered here.
final class SimulatorKeyboard: AttachedKeyboard {
    // MARK: - Property
    private static let service = "com.apple.coredevice.feature.remote.universalhidservice"
    private static let timeout: DispatchTimeInterval = .seconds(4)
    // How long the device is given to find a keyboard it made. What is pressed before it has
    // is lost where the connection ends soon after.
    private static let discovery: Duration = .milliseconds(200)
    
    var isAttached: Bool { !isDropped.withLock { isDropped in isDropped } }
    
    // XPC connections take sends and a cancel from any thread.
    nonisolated(unsafe) private let connection: xpc_connection_t
    private let queue = DispatchQueue(label: "digit.keyboard")
    private let isDropped = OSAllocatedUnfairLock(initialState: false)
    private let id = OSAllocatedUnfairLock<UInt64>(initialState: 0)
    
    // MARK: - Initializer
    /// Nil where the toolchain gives simulators no such service.
    static func attached(to simulator: Simulator) async throws -> SimulatorKeyboard? {
        // Connecting to the daemon's input service waits for the daemon to be up.
        _ = try await simulator.hid.connect()
        
        var failure: NSError?
        let port = simulator.device.lookup(service, error: &failure)
        
        guard port != 0 else {
            if failure?.domain == "com.apple.CoreSimulator.SimError", failure?.code == 405 { return nil }
            
            throw DigitError.keyboardFailed(
                reason: "the device's keyboard service could not be reached (\(failure?.localizedDescription ?? "no reason given"))"
            )
        }
        
        let keyboard = SimulatorKeyboard(connection: try connection(to: port))
        
        try await keyboard.make()
        try await Task.sleep(for: discovery)
        
        return keyboard
    }
    
    private init(connection: xpc_connection_t) {
        self.connection = connection
        
        xpc_connection_set_target_queue(connection, queue)
        xpc_connection_set_event_handler(connection) { [isDropped] event in
            guard xpc_get_type(event) == XPC_TYPE_ERROR else { return }
            
            isDropped.withLock { isDropped in isDropped = true }
        }
        xpc_connection_resume(connection)
    }
    
    // MARK: - Public
    func send(_ report: KeyboardReport) async throws {
        let bytes = report.data
        let arguments = xpc_dictionary_create_empty()
        
        bytes.withUnsafeBytes { bytes in xpc_dictionary_set_data(arguments, "_0", bytes.baseAddress!, bytes.count) }
        xpc_dictionary_set_uint64(arguments, "_1", id.withLock { id in id })
        
        // A send has no answer. A barrier does nothing itself, and is answered once what was
        // sent before it is done.
        xpc_connection_send_message(connection, Self.message("send", arguments))
        
        try await request(Self.message("connectedServices", xpc_dictionary_create_empty(), isBarrier: true)) { _ in }
    }
    
    func detach() {
        xpc_connection_cancel(connection)
    }
    
    // MARK: - Private
    /// A connection out to the port of a service inside a simulator, by the calls libxpc
    /// keeps for simulators.
    private static func connection(to port: mach_port_t) throws -> xpc_connection_t {
        typealias MakeEndpoint = @convention(c) (mach_port_t, UInt64, UInt64) -> Unmanaged<AnyObject>?
        typealias EnableHost = @convention(c) (xpc_connection_t) -> Void
        
        let libxpc = UnsafeMutableRawPointer(bitPattern: -2)
        
        guard
            let makeEndpoint = dlsym(libxpc, "xpc_endpoint_create_mach_port_4sim"),
            let enableHost = dlsym(libxpc, "xpc_connection_enable_sim2host_4sim")
        else {
            throw DigitError.keyboardFailed(reason: "this macOS has no way to connect to a service of a simulator")
        }
        
        // The endpoint takes the port over.
        guard
            let endpoint = unsafeBitCast(makeEndpoint, to: MakeEndpoint.self)(port, 0, 0)?.takeRetainedValue() as? xpc_endpoint_t
        else {
            throw DigitError.keyboardFailed(reason: "the device's keyboard service took no connection")
        }
        
        let connection = xpc_connection_create_from_endpoint(endpoint)
        
        unsafeBitCast(enableHost, to: EnableHost.self)(connection)
        
        return connection
    }
    
    /// A keyboard is attached by the usage pair, generic desktop and keyboard.
    private static func descriptor() -> xpc_object_t {
        let pair = xpc_dictionary_create_empty()
        
        xpc_dictionary_set_int64(pair, "DeviceUsagePage", 1)
        xpc_dictionary_set_int64(pair, "DeviceUsage", 6)
        
        let pairs = xpc_array_create_empty()
        
        xpc_array_append_value(pairs, pair)
        
        let descriptor = xpc_dictionary_create_empty()
        
        xpc_dictionary_set_value(descriptor, "DeviceUsagePairs", pairs)
        xpc_dictionary_set_uint64(descriptor, "PrimaryUsagePage", 1)
        xpc_dictionary_set_uint64(descriptor, "PrimaryUsage", 6)
        xpc_dictionary_set_string(descriptor, "DeviceTypeHint", "Keyboard")
        xpc_dictionary_set_string(descriptor, "Product", "Digit keyboard")
        
        return descriptor
    }
    
    private static func message(_ name: String, _ arguments: xpc_object_t, isBarrier: Bool = false) -> xpc_object_t {
        let payload = xpc_dictionary_create_empty()
        let message = xpc_dictionary_create_empty()
        
        xpc_dictionary_set_value(payload, name, arguments)
        xpc_dictionary_set_value(message, "payload", payload)
        xpc_dictionary_set_bool(message, "isBarrier", isBarrier)
        
        return message
    }
    
    private func make() async throws {
        let arguments = xpc_dictionary_create_empty()
        
        xpc_dictionary_set_value(arguments, "_0", Self.descriptor())
        
        let made = try await request(Self.message("createService", arguments)) { reply in
            xpc_dictionary_get_value(reply, "serviceID").map(xpc_uint64_get_value)
        }
        
        guard let made else {
            throw DigitError.keyboardFailed(reason: "the device made none")
        }
        
        id.withLock { id in id = made }
    }
    
    private func request<Answer: Sendable>(
        _ message: xpc_object_t,
        _ answer: @escaping @Sendable (xpc_object_t) -> Answer
    ) async throws -> Answer {
        try await withCheckedThrowingContinuation { continuation in
            let waiting = OSAllocatedUnfairLock<CheckedContinuation<Answer, any Error>?>(initialState: continuation)
            let finish: @Sendable (Result<Answer, any Error>) -> Void = { result in
                waiting.withLock { waiting in
                    waiting?.resume(with: result)
                    waiting = nil
                }
            }
            
            xpc_connection_send_message_with_reply(connection, message, queue) { reply in
                finish(
                    xpc_get_type(reply) == XPC_TYPE_ERROR
                        ? .failure(DigitError.keyboardFailed(reason: "the device dropped it"))
                        : .success(answer(reply))
                )
            }
            queue.asyncAfter(deadline: .now() + Self.timeout) {
                finish(.failure(DigitError.keyboardFailed(reason: "the device did not answer")))
            }
        }
    }
    
    deinit { xpc_connection_cancel(connection) }
}
