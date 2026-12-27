//
//  ElementSnapshotTests.swift
//  DigitTests
//
//  Created by JSilver on 11/13/26.
//

@testable import Digit
import Foundation
import Testing

@Suite("An element of the test daemon's snapshot is read as describe-ui reads one")
struct ElementSnapshotTests {
    /// The properties of the daemon's snapshot the reading takes.
    private final class Node: NSObject {
        // MARK: - Property
        @objc let elementType: NSNumber
        @objc let traits: NSNumber
        @objc let frame: NSValue
        @objc let identifier: String?
        @objc let label: String?
        @objc let value: Any?
        @objc let placeholderValue: String?
        @objc let enabled: Bool
        @objc let children: [Node]
        
        // MARK: - Initializer
        init(
            type: Int,
            traits: UInt64 = 0,
            frame: NSRect = NSRect(x: 1, y: 2, width: 3, height: 4),
            label: String? = nil,
            identifier: String? = nil,
            value: Any? = nil,
            placeholder: String? = nil,
            children: [Node] = []
        ) {
            self.elementType = NSNumber(value: type)
            self.traits = NSNumber(value: traits)
            self.frame = NSValue(rect: frame)
            self.identifier = identifier
            self.label = label
            self.value = value
            self.placeholderValue = placeholder
            self.enabled = true
            self.children = children
        }
    }
    
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("its role comes from its type where its traits name none, and an empty label or identifier is none")
    func itIsReadAsDescribeUIReadsOne() {
        // Given
        let cell = Node(type: 75, label: "", identifier: "", children: [Node(type: 9, label: "General", identifier: "settings.general")])
        
        // When
        let sut = Element(snapshot: cell)
        
        // Then
        #expect(sut.role == .container)
        #expect(sut.label == nil)
        #expect(sut.id == nil)
        #expect(sut.frame == Element.Frame(x: 1, y: 2, width: 3, height: 4))
        #expect(sut.children.map(\.role) == [.button])
        #expect(sut.children.map(\.label) == ["General"])
    }
    
    @Test("an element off the screen, whose frame is not finite, stands nowhere and can be written")
    func anInfiniteFrameIsNowhere() {
        // Given
        let cell = Node(type: 75, frame: .null, label: "General")
        
        // When
        let sut = Element(snapshot: cell)
        
        // Then
        #expect(sut.frame == Element.Frame(x: 0, y: 0, width: 0, height: 0))
        #expect(throws: Never.self) { try JSONEncoder().encode(sut) }
    }
    
    @Test("it tells that it is selected and what an empty field asks for")
    func itTellsItsState() {
        // Given
        let field = Node(type: 49, placeholder: "Name")
        // The bit of the trait `UIAccessibilityTraitSelected`.
        let button = Node(type: 9, traits: 1 << 3)
        
        // When
        let sut = (field: Element(snapshot: field), button: Element(snapshot: button))
        
        // Then
        #expect(sut.field.placeholder == "Name" && sut.field.selected == nil)
        #expect(sut.button.selected == true && sut.button.placeholder == nil)
    }
    
    @Test("a value the snapshot holds as a number is its text")
    func aNumberValueIsText() {
        // Given
        let toggle = Node(type: 40, label: "Wi-Fi", value: NSNumber(value: 1))
        
        // When
        let sut = Element(snapshot: toggle)
        
        // Then
        #expect(sut.role == .toggle)
        #expect(sut.value == "1")
    }
    
    // MARK: - Public
    // MARK: - Private
}
