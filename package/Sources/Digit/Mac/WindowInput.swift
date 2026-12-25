//
//  WindowInput.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

// The one way input goes to a window through one connection. Whatever a sequence put down
// is let go of when it ends, however it ends, the last down first.
actor WindowInput {
    // What an operation has while it runs, and no other may have beside it.
    enum Control: Hashable {
        case pointer
        case modifier(Modifier)
        case key(UInt16)
        case text
        
        // MARK: - Property
        var name: String {
            switch self {
            case .pointer: "the pointer"
            case let .modifier(modifier): modifier.rawValue
            case .key: "the key"
            case .text: "text that is being entered"
            }
        }
        
        // MARK: - Initializer
        // MARK: - Public
        // MARK: - Private
    }
    
    typealias Wait = @Sendable (Duration) async throws -> Void
    
    // MARK: - Property
    // How long an application is given to take what was sent before it is told that its
    // window is no longer key.
    private static let rest: Duration = .milliseconds(200)
    private static let gap: Duration = .milliseconds(20)
    
    private let poster: any EventPoster
    private let clock = ContinuousClock()
    private let wait: Wait
    
    private var taken: Set<Control> = []
    
    // MARK: - Initializer
    init(poster: any EventPoster, wait: @escaping Wait = { duration in try await Task.sleep(for: duration) }) {
        self.poster = poster
        self.wait = wait
    }
    
    // MARK: - Public
    func send(_ events: [TimedEvent], holding controls: [Control], to target: WindowTarget) async throws {
        if let held = controls.first(where: taken.contains) {
            throw DigitError.outOfPhase(reason: "\(held.name) is still in use by another operation")
        }
        
        taken.formUnion(controls)
        defer { taken.subtract(controls) }
        
        try poster.prepare()
        
        var down: [WindowEvent] = []
        
        do {
            // Each is sent at the time the waits before it add up to, so one that is late is
            // caught up with.
            var due = clock.now
            
            for timed in events {
                due += timed.wait
                
                if due > clock.now { try await wait(due - clock.now) }
                
                try Task.checkCancellation()
                
                down.removeAll { held in held.control == timed.event.control }
                
                // It is down from when it is tried.
                if timed.event.release != nil { down.append(timed.event) }
                
                try poster.post(timed.event, to: target)
            }
        } catch {
            _ = await letGo(of: down, to: target)
            
            throw error
        }
        
        if let failure = await letGo(of: down, to: target) { throw failure }
    }
    
    // MARK: - Private
    // Done in a cancelled task as well.
    private func letGo(of down: [WindowEvent], to target: WindowTarget) async -> (any Error)? {
        let poster = poster
        let wait = wait
        
        return await Task {
            var failure: (any Error)?
            
            for case let release? in down.reversed().map(\.release) {
                try? await wait(release.control == .keyWindow ? Self.rest : Self.gap)
                
                do {
                    try poster.post(release, to: target)
                } catch {
                    failure = failure ?? error
                }
            }
            
            return failure
        }.value
    }
}
