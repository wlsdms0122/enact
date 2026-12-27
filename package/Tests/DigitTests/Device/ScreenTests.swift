//
//  ScreenTests.swift
//  DigitTests
//
//  Created by JSilver on 8/16/26.
//

@testable import Digit
import Testing

@Suite("A screen has room in it")
struct ScreenTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("a side of zero is refused", arguments: [(0.0, 800.0), (400.0, 0.0)])
    func anEmptySideIsRefused(width: Double, height: Double) {
        // Given
        // When / Then
        #expect(throws: DigitError.self) { try Screen(width: width, height: height) }
    }
    
    @Test("a screen with both sides is accepted")
    func aScreenWithRoomIsAccepted() {
        // Given
        // When / Then
        #expect(throws: Never.self) { try Screen(width: 400, height: 800) }
    }
    
    @Test("a point is on the screen from its top left up to its far edges, which are off it", arguments: [
        (Point(x: 0, y: 0), true), (Point(x: 399.5, y: 799.5), true),
        (Point(x: 400, y: 10), false), (Point(x: 10, y: 800), false), (Point(x: -0.5, y: 10), false), (Point(x: 10, y: -0.5), false)
    ] as [(Point, Bool)])
    func farEdgesAreOffTheScreen(_ point: Point, _ expected: Bool) throws {
        // Given
        let sut = try Screen(width: 400, height: 800)
        
        // When / Then
        #expect(sut.contains(point) == expected)
    }
    
    @Test("a finger comes from the nearer edge it goes down at, the top or the bottom of two as near, and from none clear of them", arguments: [
        (Point(x: 200, y: 799), .bottom), (Point(x: 200, y: 780), .bottom), (Point(x: 200, y: 779), nil), (Point(x: 200, y: 830), .bottom),
        (Point(x: 200, y: 20), .top), (Point(x: 20, y: 400), .left), (Point(x: 380, y: 400), .right),
        (Point(x: 5, y: 790), .left), (Point(x: 10, y: 790), .bottom), (Point(x: 390, y: 10), .top), (Point(x: 200, y: 400), nil)
    ] as [(Point, ScreenEdge?)])
    func edgeIsTheNearest(_ point: Point, _ edge: ScreenEdge?) throws {
        // Given
        let sut = try Screen(width: 400, height: 800)
        
        // When / Then
        #expect(sut.edge(near: point) == edge)
    }
    
    // MARK: - Public
    // MARK: - Private
}
