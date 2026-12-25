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
    typealias Wait = @Sendable (Duration) async throws -> Void
    
    // Where the person's keys go now.
    typealias Look = @Sendable () throws -> FoundWindow.Keyboard
    
    // MARK: - Property
    // How long an application is given to take what was sent before it is told that its
    // window is no longer key.
    private static let rest: Duration = .milliseconds(200)
    private static let gap: Duration = .milliseconds(20)
    
    private let poster: any EventPoster
    private let clock = ContinuousClock()
    private let wait: Wait
    
    // What the operations that are not done have, which no other may have beside them.
    private var taken: Set<WindowEvent.Control> = []
    
    // MARK: - Initializer
    init(poster: any EventPoster, wait: @escaping Wait = { duration in try await Task.sleep(for: duration) }) {
        self.poster = poster
        self.wait = wait
    }
    
    // MARK: - Public
    // Refused, sending nothing more, once the person's keys go to another window of the
    // application.
    func send(_ events: [TimedEvent], to target: WindowTarget, looking look: @escaping Look) async throws {
        let controls = events.map(\.event.control).filter { control in control != .keyWindow }
        
        if let held = controls.first(where: taken.contains) {
            throw DigitError.outOfPhase(reason: "\(held.name) is still in use by another operation")
        }
        
        taken.formUnion(controls)
        defer { taken.subtract(controls) }
        
        try poster.prepare()
        
        var down: [WindowEvent] = []
        // Where the person's keys went when the window was told that it is key.
        var told: FoundWindow.Keyboard?
        var hasBegun = false
        
        do {
            // Each is sent at the time the waits before it add up to, so one that is late is
            // caught up with.
            var due = clock.now
            
            for timed in events {
                due += timed.wait
                
                if due > clock.now { try await wait(due - clock.now) }
                
                try Task.checkCancellation()
                
                // The input itself can move the person's keys, as one that opens a window
                // does, and what it put down is let go of all the same.
                if !timed.event.isRelease {
                    let keyboard = try look()
                    
                    guard keyboard != .inSibling else {
                        throw DigitError.windowRefused(
                            target.window,
                            reason: "another window of its application, which is in front, has the person's keys"
                        )
                    }
                    
                    if timed.event.control == .keyWindow { told = keyboard }
                }
                
                down.removeAll { held in held.control == timed.event.control }
                
                // It is down from when it is tried.
                if timed.event.release != nil { down.append(timed.event) }
                
                try poster.post(timed.event, to: target)
                
                if timed.event.control != .keyWindow { hasBegun = true }
            }
        } catch {
            _ = await letGo(of: down, to: target, told: told, looking: look)
            
            guard hasBegun, !(error is CancellationError) else { throw error }
            
            throw DigitError.inputUnfinished(reason: "\(error)")
        }
        
        if let failure = await letGo(of: down, to: target, told: told, looking: look) { throw failure }
    }
    
    // MARK: - Private
    // Done in a cancelled task as well.
    private func letGo(
        of down: [WindowEvent],
        to target: WindowTarget,
        told: FoundWindow.Keyboard?,
        looking look: @escaping Look
    ) async -> (any Error)? {
        let poster = poster
        let wait = wait
        
        return await Task {
            var failure: (any Error)?
            
            for case let release? in down.reversed().map(\.release) {
                try? await wait(release.control == .keyWindow ? Self.rest : Self.gap)
                
                if release.control == .keyWindow, Self.isPersons(try? look(), since: told) { continue }
                
                do {
                    try poster.post(release, to: target)
                } catch {
                    failure = failure ?? error
                }
            }
            
            return failure
        }.value
    }
    
    // Whether which window is key has become the person's to say since a window was told that
    // it is. In an application that was in front with no key window, the told one is key by
    // being told. Nil where the application is in front and does not say.
    private static func isPersons(_ keyboard: FoundWindow.Keyboard?, since told: FoundWindow.Keyboard?) -> Bool {
        switch keyboard {
        case .elsewhere: false
        case .inSibling: true
        case .here, .nowhere, nil: told != .nowhere
        }
    }
}
