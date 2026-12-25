//
//  MacInput.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

struct MacInput {
    // MARK: - Property
    var implementations: [Implementation] {
        [
            .perform(click),
            .perform(dragPointer),
            .perform(scroll),
            .perform(pressKey),
            .perform(insertText),
            .perform(performAction)
        ]
    }
    
    private let finder: WindowFinder
    private let input: WindowInput
    
    // MARK: - Initializer
    init(finder: WindowFinder, input: WindowInput) {
        self.finder = finder
        self.input = input
    }
    
    // MARK: - Public
    // MARK: - Private
    private func click(_ operation: ClickOperator) async throws {
        let window = try shown(operation.window)
        
        _ = try window.place(of: operation.point)
        
        try await send(to: window) { sequence in sequence.click(operation) }
    }
    
    private func dragPointer(_ operation: DragPointerOperator) async throws {
        let window = try shown(operation.window)
        
        _ = try window.place(of: operation.stroke.start)
        _ = try window.place(of: operation.stroke.end)
        
        try await send(to: window) { sequence in sequence.drag(operation) }
    }
    
    private func scroll(_ operation: ScrollOperator) async throws {
        let window = try shown(operation.window)
        
        _ = try window.place(of: operation.point)
        
        try await send(to: window) { sequence in sequence.scroll(operation) }
    }
    
    private func pressKey(_ operation: PressKeyOperator) async throws {
        let code = try MacKeyboard().code(of: operation.press)
        let modifiers = operation.modifiers + (operation.press.shifted ? [.shift] : [])
        let window = try shown(finder.number(named: operation))
        
        try await send(to: window) { sequence in sequence.press(code, holding: modifiers) }
    }
    
    private func insertText(_ operation: InsertTextOperator) async throws {
        let window = try shown(operation.window)
        
        try await send(to: window) { sequence in sequence.insert(operation.text) }
    }
    
    // It is the element's own, so the window need not be shown nor be key.
    private func performAction(_ operation: PerformActionOperator) async throws {
        let window = try finder.window(operation.window)
        let place = try window.place(of: operation.point)
        let offering = HitTest(try window.elements()).elements(at: place).reversed().lazy
            .compactMap { element in
                AccessibilityAction.offered(as: element.actions)
                    .first { action in action.word == operation.action }
                    .map { action in (element, action) }
            }
            .first
        
        guard let (element, action) = offering else {
            throw DigitError.actionFailed(operation.action, reason: "no element at the point offers it")
        }
        
        try element.perform(action.name)
    }
    
    private func send(to window: FoundWindow, _ events: (InputSequence) -> [TimedEvent]) async throws {
        let target = window.target
        
        try await input.send(events(InputSequence(isKey: window.keyboard == .here)), to: target) { [finder] in
            try finder.keyboard(of: target)
        }
    }
    
    // The window, where it takes input that is sent to it.
    private func shown(_ number: Int) throws -> FoundWindow {
        let window = try finder.window(number)
        
        guard window.isShown else {
            throw DigitError.windowRefused(
                number,
                reason: "it is minimized, on another Space or of an application that is hidden"
            )
        }
        
        return window
    }
}
