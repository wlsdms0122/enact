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
        let window = try taking(operation.window)
        
        _ = try window.place(of: operation.point)
        
        try await input.send(
            InputSequence(isKey: window.keyboard == .here).click(operation),
            holding: [.pointer] + operation.modifiers.map(WindowInput.Control.modifier),
            to: window.target
        )
    }
    
    private func dragPointer(_ operation: DragPointerOperator) async throws {
        let window = try taking(operation.window)
        
        _ = try window.place(of: operation.stroke.start)
        _ = try window.place(of: operation.stroke.end)
        
        try await input.send(
            InputSequence(isKey: window.keyboard == .here).drag(operation),
            holding: [.pointer] + operation.modifiers.map(WindowInput.Control.modifier),
            to: window.target
        )
    }
    
    private func scroll(_ operation: ScrollOperator) async throws {
        let window = try taking(operation.window)
        
        _ = try window.place(of: operation.point)
        
        try await input.send(
            InputSequence(isKey: window.keyboard == .here).scroll(operation),
            holding: [.pointer],
            to: window.target
        )
    }
    
    private func pressKey(_ operation: PressKeyOperator) async throws {
        let code = try MacKeyboard().code(of: operation.press)
        let modifiers = operation.modifiers + (operation.press.shifted ? [.shift] : [])
        let window = try taking(finder.number(named: operation))
        
        try await input.send(
            InputSequence(isKey: window.keyboard == .here).press(code, holding: modifiers),
            holding: [.key(code)] + modifiers.map(WindowInput.Control.modifier),
            to: window.target
        )
    }
    
    private func insertText(_ operation: InsertTextOperator) async throws {
        let window = try taking(operation.window)
        
        try await input.send(
            InputSequence(isKey: window.keyboard == .here).insert(operation.text),
            holding: [.text],
            to: window.target
        )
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
    
    // The window, where it takes input that is sent to it.
    private func taking(_ number: Int) throws -> FoundWindow {
        let window = try finder.window(number)
        
        guard window.isShown else {
            throw DigitError.windowRefused(
                number,
                reason: "it is minimized, on another Space or of an application that is hidden"
            )
        }
        
        guard window.keyboard != .inSibling else {
            throw DigitError.windowRefused(
                number,
                reason: "another window of its application, which is in front, has the person's keys"
            )
        }
        
        return window
    }
}
