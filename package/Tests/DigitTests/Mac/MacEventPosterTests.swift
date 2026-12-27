//
//  MacEventPosterTests.swift
//  DigitTests
//
//  Created by JSilver on 12/25/26.
//

import CoreGraphics
@testable import Digit
import Foundation
import Testing

/// The events are made and sent nowhere.
@Suite("An event of a window is made as macOS takes it")
struct MacEventPosterTests {
    // MARK: - Property
    private static let target = WindowTarget(process: 1, window: 77, origin: Point(x: 100, y: 50))
    private static let point = Point(x: 10, y: 20)
    
    // MARK: - Initializer
    // MARK: - Test
    @Test("a press says its button, its count and what is held, at its place in the window and on the displays", arguments: [
        (PointerButton.left, CGEventType.leftMouseDown, 0),
        (.right, .rightMouseDown, 1),
        (.middle, .otherMouseDown, 2)
    ] as [(PointerButton, CGEventType, Int64)])
    func makesAPress(_ button: PointerButton, _ type: CGEventType, _ number: Int64) throws {
        // Given
        let press = WindowEvent.button(button, .down, at: Self.point, count: 2, modifiers: [.shift, .command])
        
        // When
        let sut = try #require(try MacEventPoster().made(of: press, in: Self.target))
        
        // Then
        #expect(sut.type == type)
        #expect(sut.location == CGPoint(x: 110, y: 70))
        #expect(sut.flags == [.maskShift, .maskCommand])
        #expect(sut.getIntegerValueField(.mouseEventButtonNumber) == number)
        #expect(sut.getIntegerValueField(.mouseEventClickState) == 2)
        #expect(sut.getIntegerValueField(.mouseEventWindowUnderMousePointer) == 77)
        #expect(sut.getIntegerValueField(try #require(CGEventField(rawValue: 51))) == 77)
    }
    
    @Test("a wheel that asks for what is below and to the right turns down and to the right in points", arguments: [
        ([], []), ([.command, .option], [.maskCommand, .maskAlternate])
    ] as [(Set<Modifier>, CGEventFlags)])
    func makesATurn(_ modifiers: Set<Modifier>, _ flags: CGEventFlags) throws {
        // Given
        let turn = WindowEvent.wheel(dx: 7, dy: 80, at: Self.point, modifiers: modifiers)
        
        // When
        let sut = try #require(try MacEventPoster().made(of: turn, in: Self.target))
        
        // Then
        #expect(sut.type == .scrollWheel)
        #expect(sut.location == CGPoint(x: 110, y: 70))
        #expect(sut.flags == flags)
        #expect(sut.getIntegerValueField(.scrollWheelEventPointDeltaAxis1) == -80)
        #expect(sut.getIntegerValueField(.scrollWheelEventPointDeltaAxis2) == -7)
    }
    
    @Test("a key says its number and what is held, and a modifier that what is held changed")
    func makesAKey() throws {
        // Given
        // When
        let letter = try #require(try MacEventPoster().made(of: .key(38, isDown: true, modifiers: [.command]), in: Self.target))
        let arrow = try #require(try MacEventPoster().made(of: .key(126, isDown: false, modifiers: [.shift]), in: Self.target))
        let home = try #require(try MacEventPoster().made(of: .key(115, isDown: true, modifiers: []), in: Self.target))
        let shift = try #require(
            try MacEventPoster().made(of: .modifier(.shift, isDown: true, held: [.shift, .option]), in: Self.target)
        )
        
        // Then
        #expect(letter.type == .keyDown && letter.flags == .maskCommand)
        #expect(letter.getIntegerValueField(.keyboardEventKeycode) == 38)
        #expect(arrow.type == .keyUp && arrow.flags == [.maskNumericPad, .maskSecondaryFn, .maskShift])
        #expect(home.flags == .maskSecondaryFn)
        #expect(shift.type == .flagsChanged && shift.flags == [.maskShift, .maskAlternate])
    }
    
    @Test("a character is carried as it is written", arguments: ["a", "가", "👩‍👩‍👧‍👦", "é"])
    func makesText(_ character: String) throws {
        // Given
        // When
        let sut = try #require(try MacEventPoster().made(of: .text(character, isDown: true), in: Self.target))
        
        // Then
        var units = [UniChar](repeating: 0, count: 64)
        var count = 0
        
        sut.keyboardGetUnicodeString(maxStringLength: units.count, actualStringLength: &count, unicodeString: &units)
        #expect(String(utf16CodeUnits: units, count: count) == character)
        #expect(sut.flags == [])
    }
    
    // MARK: - Public
    // MARK: - Private
}
