//
//  WindowInputTests.swift
//  DigitTests
//
//  Created by JSilver on 12/25/26.
//

import Foundation
import os
import Testing
@testable import Digit

@Suite("What input puts down in a window is let go of however it ends")
struct WindowInputTests {
    // Holds the wait of one number until it is let through.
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
    
    private static func drag() throws -> [TimedEvent] {
        InputSequence(isKey: false).drag(
            DragPointerOperator(
                window: 7,
                try Stroke(start: start, end: Point(x: 100, y: 0), duration: 0.2),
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
            keyboard: keyboard,
            elements: { [] },
            hasSheet: { false }
        )
    }
    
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
    
    @Test("an operation of the pointer is refused while another is not done, and one that shares nothing goes on")
    func onePointerAtATime() async throws {
        // Given
        let stage = MacStage()
        let turnstile = Turnstile(stoppingAt: 8)
        let sut = WindowInput(poster: stage) { _ in await turnstile.pass() }
        let events = try Self.drag()
        let dragging = Task { try await sut.send(events, to: Self.window(.elsewhere)) { .elsewhere } }
        
        await turnstile.arrived()
        
        // When
        let refusal = await #expect(throws: DigitError.self) {
            try await sut.send(events, to: Self.window(.elsewhere)) { .elsewhere }
        }
        try await sut.send(InputSequence(isKey: true).insert("a"), to: Self.window(.here)) { .here }
        await turnstile.open()
        try await dragging.value
        try await sut.send(events, to: Self.window(.elsewhere)) { .elsewhere }
        
        // Then
        #expect(refusal?.refusesArgument == true)
        #expect(stage.sent.contains(.text("a", isDown: true)))
        #expect(stage.sent.filter { event in event == .keyWindow(false) }.count == 2)
    }
    
    @Test("text that holds a line break has the return key while it is entered")
    func textHasTheKeysItPresses() async throws {
        // Given
        let stage = MacStage()
        let turnstile = Turnstile(stoppingAt: 2)
        let sut = WindowInput(poster: stage) { _ in await turnstile.pass() }
        let sequence = InputSequence(isKey: true)
        let inserting = Task { try await sut.send(sequence.insert("a\n"), to: Self.window(.here)) { .here } }
        
        await turnstile.arrived()
        
        // When
        let refusal = await #expect(throws: DigitError.self) {
            try await sut.send(sequence.press(36, holding: []), to: Self.window(.here)) { .here }
        }
        try await sut.send(sequence.press(0, holding: []), to: Self.window(.here)) { .here }
        await turnstile.open()
        try await inserting.value
        
        // Then
        #expect(refusal?.refusesArgument == true)
        #expect(stage.sent.filter { event in event.control == .key(36) }.count == 2)
    }
}
