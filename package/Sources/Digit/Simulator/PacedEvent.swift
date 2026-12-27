//
//  PacedEvent.swift
//  Digit
//
//  Created by JSilver on 12/24/26.
//

import FBSimulatorControl
import Foundation

/// The parts of an event, each given at the time the delays before it add up to. A sleep
/// ends later than it was asked to, and a stroke has one for every point it goes, so each
/// is until a time, and what is late is caught up with. The time is counted from the first
/// delay, as what comes before it can take long to send. An event inside the event has a
/// time of its own, counted anew, so it lasts as long as it says however late it begins.
struct PacedEvent: AsyncSequence {
    struct AsyncIterator: AsyncIteratorProtocol {
        // MARK: - Property
        private let clock = ContinuousClock()
        private var spans: ArraySlice<ArraySlice<SimulatorHIDEvent>>
        private var due: ContinuousClock.Instant?
        
        // MARK: - Initializer
        init(_ spans: [[SimulatorHIDEvent]]) {
            self.spans = spans.map { span in span[...] }[...]
        }
        
        // MARK: - Public
        mutating func next() async throws -> SimulatorHIDEvent? {
            while var span = spans.popFirst() {
                while let part = span.popFirst() {
                    guard case let .delay(duration) = part else {
                        spans.insert(span, at: spans.startIndex)
                        
                        try await wait()
                        
                        return part
                    }
                    
                    due = (due ?? clock.now) + .seconds(duration)
                }
                
                try await wait()
                
                due = nil
            }
            
            return nil
        }
        
        // MARK: - Private
        private func wait() async throws {
            guard let due else { return }
            
            try await clock.sleep(until: due)
        }
    }
    
    // MARK: - Property
    private let event: SimulatorHIDEvent
    
    // MARK: - Initializer
    init(_ event: SimulatorHIDEvent) {
        self.event = event
    }
    
    // MARK: - Public
    func makeAsyncIterator() -> AsyncIterator {
        AsyncIterator(Self.spans(of: event))
    }
    
    // MARK: - Private
    /// The parts that share one time, in order.
    private static func spans(of event: SimulatorHIDEvent) -> [[SimulatorHIDEvent]] {
        guard case let .composite(events) = event else { return [[event]] }
        
        return events.reduce(into: [[]]) { spans, event in
            if case .composite = event {
                spans += Self.spans(of: event) + [[]]
            } else {
                spans[spans.count - 1].append(event)
            }
        }
    }
}
