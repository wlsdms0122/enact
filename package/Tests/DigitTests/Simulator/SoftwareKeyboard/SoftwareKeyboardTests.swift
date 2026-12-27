//
//  SoftwareKeyboardTests.swift
//  DigitTests
//
//  Created by JSilver on 12/24/26.
//

@testable import Digit
import Foundation
import os
import Testing

@Suite("Typing on the software keyboard leaves it as it was found")
struct SoftwareKeyboardTests {
    /// A field, and an English and a Korean keyboard that Next keyboard switches between.
    private final class Phone: Sendable {
        struct State {
            var text = ""
            var keyboard = 0
            var isShown = true
        }
        
        // MARK: - Property
        private static let keyboards: [(name: String, keys: [String])] = [
            ("English (US)", ["a", "b"]),
            ("한국어", ["ㄱ", "ㅏ"])
        ]
        
        var text: String { state.withLock { state in state.text } }
        var keyboard: String { Self.keyboards[state.withLock { state in state.keyboard }].name }
        
        private let limit: Int
        private let cancelling: String?
        private let state = OSAllocatedUnfairLock(initialState: State())
        
        // MARK: - Initializer
        /// The field takes `limit` characters, and the task that taps `cancelling` is
        /// cancelled in it.
        init(limit: Int = .max, cancelling: String? = nil) {
            self.limit = limit
            self.cancelling = cancelling
        }
        
        // MARK: - Public
        func typing() -> SoftwareKeyboard {
            SoftwareKeyboard(
                read: { self.screen() },
                tap: { point in
                    try Task.checkCancellation()
                    self.tap(point)
                },
                press: { _ in self.dismiss() }
            )
        }
        
        // MARK: - Private
        /// Each key is a point wide and stands at its place in the row.
        private static func row(of keyboard: Int) -> [Element] {
            let next = keyboards[(keyboard + 1) % keyboards.count].name
            let labels = keyboards[keyboard].keys + ["Next keyboard"]
            
            return labels.enumerated().map { index, label in
                Element(
                    label: label,
                    value: label == "Next keyboard" ? next : nil,
                    role: .key,
                    frame: Element.Frame(x: Double(index), y: 0, width: 1, height: 1)
                )
            }
        }
        
        private func screen() -> TypingScreen {
            state.withLock { state in
                guard state.isShown else { return TypingScreen([]) }
                
                let field = Element(
                    value: state.text,
                    role: .field,
                    frame: Element.Frame(x: 0, y: 10, width: 10, height: 1)
                )
                
                return TypingScreen([field] + Self.row(of: state.keyboard))
            }
        }
        
        private func tap(_ point: Point) {
            state.withLock { state in
                let keys = Self.keyboards[state.keyboard].keys
                let index = Int(point.x)
                
                guard index < keys.count else {
                    state.keyboard = (state.keyboard + 1) % Self.keyboards.count
                    
                    return
                }
                
                if state.text.count < limit { state.text += keys[index] }
                if keys[index] == cancelling { withUnsafeCurrentTask { task in task?.cancel() } }
            }
        }
        
        /// A return in a search field runs the search, and the field and its keys go.
        private func dismiss() {
            state.withLock { state in state.isShown = false }
        }
    }
    
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("text of two keyboards is typed, and the first is back on the screen")
    func textOfTwoKeyboardsIsTyped() async throws {
        // Given
        let phone = Phone()
        let sut = phone.typing()
        
        // When
        try await sut.type("a가b")
        
        // Then
        #expect(phone.text == "aㄱㅏb")
        #expect(phone.keyboard == "English (US)")
    }
    
    @Test("a return that takes the keyboard away ends the text typed", arguments: ["ab\n", "a가\n"])
    func returnMayTakeTheKeyboardAway(_ text: String) async throws {
        // Given
        let phone = Phone()
        let sut = phone.typing()
        
        // When / Then
        try await sut.type(text)
    }
    
    @Test("typing that fails goes back to the keyboard it was found on, and tells why it failed")
    func failedTypingGoesBack() async {
        // Given
        let phone = Phone(limit: 1)
        let sut = phone.typing()
        
        // When
        let error = await #expect(throws: DigitError.self) { try await sut.type("a가") }
        
        // Then
        #expect(error?.description.contains("typed nothing") == true)
        #expect(phone.keyboard == "English (US)")
    }
    
    @Test("typing that is cancelled goes back to the keyboard it was found on")
    func cancelledTypingGoesBack() async {
        // Given
        let phone = Phone(cancelling: "ㄱ")
        let sut = phone.typing()
        
        // When
        let typing = Task { try await sut.type("a가") }
        
        // Then
        await #expect(throws: CancellationError.self) { try await typing.value }
        #expect(phone.text == "aㄱ")
        #expect(phone.keyboard == "English (US)")
    }
    
    @Test("a character on no keyboard is refused with nothing typed and the keyboard as it was")
    func untypeableTextTypesNothing() async {
        // Given
        let phone = Phone()
        let sut = phone.typing()
        
        // When
        let error = await #expect(throws: DigitError.self) { try await sut.type("aé") }
        
        // Then
        #expect(error?.refusesArgument == true)
        #expect(phone.text.isEmpty)
        #expect(phone.keyboard == "English (US)")
    }
    
    // MARK: - Public
    // MARK: - Private
}
