//
//  ElementSimulatorTests.swift
//  DigitTests
//
//  Created by JSilver on 12/24/26.
//

import CoreGraphics
import FBSimulatorAX
import FBSimulatorControl
import Foundation
import Testing
@testable import Digit

@Suite("An element of the accessibility tree is read whatever its frame and its value are")
struct ElementSimulatorTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("an element with no finite frame stands nowhere, and the ones about it are read as they are", arguments: [
        AccessibilityFrame(x: .infinity, y: .infinity, width: 0, height: 0),
        AccessibilityFrame(x: 1, y: .nan, width: 3, height: 4),
        nil
    ] as [AccessibilityFrame?])
    func aFrameThatIsNoneIsNowhere(_ frame: AccessibilityFrame?) throws {
        // Given
        let application = element(
            frame: AccessibilityFrame(x: 0, y: 0, width: 402, height: 874),
            children: [element(frame: frame), element(frame: AccessibilityFrame(x: 1, y: 2, width: 3, height: 4))]
        )
        let turned = SpringBoardFrames(process: 50, rotation: .clockwise, upright: CGSize(width: 669, height: 951))
        
        // When
        let sut = Element(application)
        let onSpringBoard = Element(element(frame: frame), springBoardFrames: turned)
        
        // Then
        #expect(sut.children.map(\.frame) == [.nowhere, Element.Frame(x: 1, y: 2, width: 3, height: 4)])
        #expect(onSpringBoard.frame == .nowhere)
        #expect(throws: Never.self) { try JSONEncoder().encode(sut) }
    }
    
    @Test("a value is its text, a number and a flag among them", arguments: [
        (.string("50%"), "50%"),
        (.string(""), ""),
        (.bool(true), "1"),
        (.bool(false), "0"),
        (.int(1), "1"),
        (.double(0.5), "0.5"),
        (.double(1), "1"),
        (.double(.infinity), nil),
        (.array([.int(1)]), nil)
    ] as [(AccessibilityAttributeValue, String?)])
    func aScalarIsItsText(_ value: AccessibilityAttributeValue, _ expected: String?) {
        // Given
        var read = element(frame: nil)
        read.value = .some(value)
        
        // When
        let sut = Element(read)
        
        // Then
        #expect(sut.value == expected)
    }
    
    // MARK: - Private
    private func element(
        frame: AccessibilityFrame?,
        children: [AccessibilityDocumentElement] = []
    ) -> AccessibilityDocumentElement {
        var element = AccessibilityDocumentElement(children: children)
        element.frame = .some(frame)
        element.pid = 50
        
        return element
    }
}
