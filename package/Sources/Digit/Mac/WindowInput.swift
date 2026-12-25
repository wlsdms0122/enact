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
    // Goes on only while the person's keys go where they went when the window was found.
    func send(_ events: [TimedEvent], to window: FoundWindow, looking look: @escaping Look) async throws {
        let controls = events.map(\.event.control).filter { control in control != .keyWindow }
        
        if let held = controls.first(where: taken.contains) {
            throw DigitError.outOfPhase(reason: "\(held.name) is still in use by another operation")
        }
        
        taken.formUnion(controls)
        defer { taken.subtract(controls) }
        
        try poster.prepare()
        
        var down: [WindowEvent] = []
        var hasBegun = false
        // Once they were seen to leave the application, being in it is having come to it.
        var start = window.keyboard
        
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
                    
                    if keyboard == .elsewhere { start = .elsewhere }
                    
                    if Self.isPersons(keyboard, since: window.keyboard) {
                        down.removeAll { held in held.control == .keyWindow }
                    }
                    
                    guard Self.isSame(keyboard, as: window.keyboard) else {
                        throw DigitError.windowRefused(window.number, reason: "the person's keys go to \(keyboard.rawValue)")
                    }
                }
                
                down.removeAll { held in held.control == timed.event.control }
                
                // It is down from when it is tried.
                if timed.event.release != nil { down.append(timed.event) }
                
                try poster.post(timed.event, to: window.target)
                
                hasBegun = timed.isAsked
            }
        } catch {
            _ = await letGo(of: down, to: window, since: start, looking: look)
            
            guard hasBegun, !(error is CancellationError) else { throw error }
            
            throw DigitError.inputUnfinished(reason: "\(error)")
        }
        
        if let failure = await letGo(of: down, to: window, since: start, looking: look) { throw failure }
    }
    
    // MARK: - Private
    // Done in a cancelled task as well.
    private func letGo(
        of down: [WindowEvent],
        to window: FoundWindow,
        since start: FoundWindow.Keyboard,
        looking look: @escaping Look
    ) async -> (any Error)? {
        let poster = poster
        let wait = wait
        
        return await Task {
            var failure: (any Error)?
            
            for case let release? in down.reversed().map(\.release) {
                try? await wait(release.control == .keyWindow ? Self.rest : Self.gap)
                
                // An application in front that does not say is taken as one with no key window.
                if release.control == .keyWindow,
                    Self.isPersons((try? look()) ?? .nowhere, since: start) { continue }
                
                do {
                    try poster.post(release, to: window.target)
                } catch {
                    failure = failure ?? error
                }
            }
            
            return failure
        }.value
    }
    
    // In an application that had no key window, the window is key by being told that it is.
    private static func isSame(_ keyboard: FoundWindow.Keyboard, as start: FoundWindow.Keyboard) -> Bool {
        keyboard != .inSibling && (keyboard == start || (start == .nowhere && keyboard == .here))
    }
    
    // Whether they have come to the application, so which of its windows is key is theirs.
    private static func isPersons(_ keyboard: FoundWindow.Keyboard, since start: FoundWindow.Keyboard) -> Bool {
        keyboard != .elsewhere && keyboard != .locked && !isSame(keyboard, as: start)
    }
}
