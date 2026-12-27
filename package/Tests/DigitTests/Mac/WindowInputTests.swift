//
//  WindowInputTests.swift
//  DigitTests
//
//  Created by JSilver on 12/25/26.
//

@testable import Digit
import Foundation
import os
import Testing

@Suite("What input puts down in a window is let go of however it ends")
struct WindowInputTests {
    /// Holds the wait of one number until it is let through.
    private actor Turnstile {
        // MARK: - Property
        private let stop: Int
        private var count = 0
        private var held: CheckedContinuation<Void, Never>?
        private var arrival: CheckedContinuation<Void, Never>?
        
        // MARK: - Initializer
        init(stoppingAt stop: Int) { self.stop = stop }
        
        // MARK: - Public
        func pass() async {
            count += 1
            
            guard count == stop else { return }
            
            arrival?.resume()
            arrival = nil
            await withCheckedContinuation { continuation in held = continuation }
        }
        
        func arrived() async {
            guard count < stop else { return }
            
            await withCheckedContinuation { continuation in arrival = continuation }
        }
        
        func open() {
            held?.resume()
            held = nil
        }
        
        // MARK: - Private
    }
    
    // MARK: - Property
    private static let start = Point(x: 0, y: 0)
    
    // MARK: - Initializer
    // MARK: - Test
    @Test("a drag that is stopped lets the button go at the last point it was sent, then the modifier and the window")
    func aStoppedDragLetsGo() async throws {
        // Given
        let stage = MacStage()
        let turnstile = Turnstile(stoppingAt: 8)
        let sut = WindowInput(poster: stage) { _ in await turnstile.pass() }
        let events = try Self.drag()
        
        // When
        let dragging = Task { try await sut.send(events, to: Self.window(.elsewhere)) { .elsewhere } }
        
        await turnstile.arrived()
        dragging.cancel()
        await turnstile.open()
        
        // Then
        await #expect(throws: CancellationError.self) { try await dragging.value }
        
        let last = try #require(stage.sent.compactMap { event -> Point? in
            if case let .button(_, .dragged, point, _, _) = event { point } else { nil }
        }.last)
        
        #expect(last.x > 0 && last.x < 100)
        #expect(stage.sent.suffix(3) == [
            .button(.left, .up, at: last, count: 1, modifiers: [.option]),
            .modifier(.option, isDown: false, held: []),
            .keyWindow(false)
        ])
    }
    
    @Test("input that stopped as the person left tells nothing back to a window they have come back to")
    func aPersonWhoIsBackKeepsTheWindow() async throws {
        // Given
        let stage = MacStage()
        let sut = WindowInput(poster: stage) { _ in }
        let places = OSAllocatedUnfairLock(initialState: [FoundWindow.Keyboard.nowhere, .here, .elsewhere])
        
        // When
        let refusal = await #expect(throws: DigitError.self) {
            try await sut.send(InputSequence(isKey: false).insert("ab"), to: Self.window(.nowhere)) {
                places.withLock { left in left.isEmpty ? .here : left.removeFirst() }
            }
        }
        
        // Then
        #expect(refusal?.description.contains("another application") == true)
        #expect(stage.sent == [.keyWindow(true), .text("a", isDown: true), .text("a", isDown: false)])
    }
    
    @Test("the person is seen to come while the pointer rests, and the button is let go of where it is")
    func aRestIsLookedThrough() async throws {
        // Given
        let stage = MacStage()
        let sut = WindowInput(poster: stage)
        let corner = Point(x: 10, y: 0)
        let events = try InputSequence(isKey: false).drag(
            DragPointerOperator(window: 7, from: Self.start, steps: [
                .move(to: corner, duration: 0.02), .rest(duration: 60), .move(to: Self.start, duration: 0.02)
            ])
        )
        let hasMoved = OSAllocatedUnfairLock(initialState: false)
        stage.reaction = { event in
            if case .button(_, .dragged, _, _, _) = event { hasMoved.withLock { moved in moved = true } }
        }
        
        // When
        let refusal = await #expect(throws: DigitError.self) {
            try await sut.send(events, to: Self.window(.elsewhere)) {
                hasMoved.withLock { moved in moved } ? .here : .elsewhere
            }
        }
        
        // Then
        #expect(refusal?.description.contains("only part of the input") == true)
        #expect(stage.sent.suffix(2) == [
            .button(.left, .dragged, at: corner, count: 1, modifiers: []),
            .button(.left, .up, at: corner, count: 1, modifiers: [])
        ])
    }
    
    @Test("input is refused, and sends nothing, while other input is not done, whatever either is", arguments: ["drag", "text"])
    func oneAtATime(_ first: String) async throws {
        // Given
        let stage = MacStage()
        let turnstile = Turnstile(stoppingAt: 8)
        let sut = WindowInput(poster: stage) { _ in await turnstile.pass() }
        let sequence = InputSequence(isKey: false)
        let drag = try Self.drag()
        let events = first == "drag" ? drag : sequence.insert("a long text")
        let going = Task { try await sut.send(events, to: Self.window(.elsewhere)) { .elsewhere } }
        
        await turnstile.arrived()
        
        let sent = stage.sent
        let others = [
            drag,
            try sequence.click(ClickOperator(window: 7, at: Self.start)),
            try sequence.scroll(ScrollOperator(window: 7, at: Self.start, dx: 0, dy: 1)),
            sequence.press(0, holding: []),
            sequence.insert("b")
        ]
        
        // When
        for other in others {
            let refusal = await #expect(throws: DigitError.self) {
                try await sut.send(other, to: Self.window(.elsewhere)) { .elsewhere }
            }
            
            // Then
            #expect(refusal?.refusesArgument == true)
        }
        
        #expect(stage.sent == sent)
        await turnstile.open()
        try await going.value
        try await sut.send(sequence.insert("b"), to: Self.window(.elsewhere)) { .elsewhere }
        #expect(stage.sent.filter { event in event == .keyWindow(false) }.count == 2)
    }
    
    // MARK: - Public
    // MARK: - Private
    private static func drag() throws -> [TimedEvent] {
        try InputSequence(isKey: false).drag(
            DragPointerOperator(
                window: 7,
                from: start,
                steps: [.move(to: Point(x: 100, y: 0), duration: 0.2)],
                modifiers: [.option]
            )
        )
    }
    
    private static func window(_ keyboard: FoundWindow.Keyboard) -> FoundWindow {
        FoundWindow(
            number: 7,
            process: 1,
            title: nil,
            frame: Element.Frame(x: 0, y: 0, width: 400, height: 300),
            isMinimized: false,
            isShown: true,
            isKey: false,
            keyboard: keyboard,
            elements: { [] },
            hasSheet: { false }
        )
    }
}
