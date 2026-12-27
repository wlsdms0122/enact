//
//  KeyplaneTests.swift
//  DigitTests
//
//  Created by JSilver on 12/24/26.
//

@testable import Digit
import Foundation
import Testing

@Suite("A keyplane holds the keys the keyboard shows and where a tap lands on each")
struct KeyplaneTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("a key accessibility gives no frame is not one that can be tapped")
    func aKeyWithNoFrameIsLeftOut() {
        // Given
        let keys = [
            Element(label: "a", role: .key, frame: .nowhere),
            Element(label: "b", role: .key, frame: Element.Frame(x: 40, y: 600, width: 40, height: 50))
        ]
        
        // When
        let sut = Keyplane(keys)
        
        // Then
        #expect(sut.points == [.character("b"): Point(x: 60, y: 625)])
        #expect(sut.state.keys == [.character("b")])
    }
    
    // MARK: - Public
    // MARK: - Private
}
