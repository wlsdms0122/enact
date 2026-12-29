//
//  SignalWaiter.swift
//  Digit
//
//  Created by JSilver on 8/16/26.
//

import Foundation

public final class SignalWaiter: @unchecked Sendable {
    // MARK: - Property
    // The signals that stop a command: an interrupt, a termination, and the hangup of a
    // terminal that closes. A command started to outlive its terminal, as by nohup, ignores
    // the last from its start. That is read once, before a waiter ignores it.
    public static let stopping: [Int32] = [SIGINT, SIGTERM] + (isIgnored(SIGHUP) ? [] : [SIGHUP])
    
    // Whether one of the signals arrived, waited for or not.
    public var hasArrived: Bool {
        lock.lock()
        defer { lock.unlock() }
        
        return !received.isEmpty
    }
    
    private let signals: [Int32]
    private let lock = NSLock()
    
    private var sources: [DispatchSourceSignal] = []
    // Each as its bits. In an optional of a handler SIG_IGN reads as nil, and a loop over
    // the handlers ends at it.
    private var previous: [Int32: UInt] = [:]
    private var waiting: [UUID: AsyncStream<Never>.Continuation] = [:]
    private var received: Set<Int32> = []
    
    // MARK: - Initializer
    public init(_ signals: [Int32] = SignalWaiter.stopping) {
        self.signals = signals
        
        lock.lock()
        
        for number in signals {
            let source = DispatchSource.makeSignalSource(signal: number, queue: .global())
            source.setEventHandler { [weak self] in self?.fire(number) }
            source.resume()
            
            sources.append(source)
        }
        
        for number in signals {
            previous[number] = unsafeBitCast(signal(number, SIG_IGN), to: UInt.self)
        }
        
        lock.unlock()
    }
    
    // MARK: - Public
    /// Gives each signal its default action, which ends the process, in one started ignoring
    /// it as well.
    public static func restoreDefaults() {
        for number in stopping { signal(number, SIG_DFL) }
    }
    
    /// Returns once one of the signals has arrived, or the task is cancelled.
    public func wait() async {
        let waiter = UUID()
        let (arrival, continuation) = AsyncStream<Never>.makeStream()
        
        lock.withLock {
            if received.isEmpty { waiting[waiter] = continuation } else { continuation.finish() }
        }
        
        for await _ in arrival {}
        
        lock.withLock { waiting[waiter] = nil }
    }
    
    /// Does the work, cancelled once one of the signals has arrived or the task is.
    public func cancelling<Value: Sendable>(
        _ work: @escaping @Sendable () async throws -> Value
    ) async throws -> Value {
        let working = Task { try await work() }
        let stopping = Task {
            await wait()
            
            if hasArrived { working.cancel() }
        }
        defer { stopping.cancel() }
        
        return try await withTaskCancellationHandler {
            try await working.value
        } onCancel: {
            working.cancel()
        }
    }
    
    /// Gives the signals back as they were, ignored where another waiter still holds them, or
    /// has the next end the process, one started ignoring them as well. A hangup that arrived
    /// stays ignored: a terminal that closes can send it more than once, and the next is no
    /// second asking to stop.
    public func disarm(endingAtNext isEnding: Bool = false) {
        lock.lock()
        
        let sources = self.sources
        let previous = self.previous.filter { number, _ in number != SIGHUP || !received.contains(number) }
        self.sources = []
        self.previous = [:]
        
        lock.unlock()
        
        sources.forEach { $0.cancel() }
        
        for (number, handler) in previous {
            signal(number, isEnding ? SIG_DFL : unsafeBitCast(handler, to: sig_t?.self))
        }
    }
    
    // MARK: - Private
    private static func isIgnored(_ number: Int32) -> Bool {
        var action = sigaction()
        
        sigaction(number, nil, &action)
        
        return unsafeBitCast(action.__sigaction_u.__sa_handler, to: UInt.self) == unsafeBitCast(SIG_IGN, to: UInt.self)
    }
    
    private func fire(_ number: Int32) {
        lock.withLock {
            received.insert(number)
            waiting.values.forEach { waiter in waiter.finish() }
        }
    }
}
