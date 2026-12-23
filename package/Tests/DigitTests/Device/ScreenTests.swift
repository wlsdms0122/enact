//
//  ScreenTests.swift
//  DigitTests
//
//  Created by JSilver on 8/16/26.
//

import Testing
@testable import Digit

@Suite("A screen has room in it")
struct ScreenTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("a side of zero is refused", arguments: [(0.0, 800.0), (400.0, 0.0)])
    func anEmptySideIsRefused(width: Double, height: Double) {
        // When / Then
        #expect(throws: DigitError.self) { try Screen(width: width, height: height) }
    }
    
    @Test("a screen with both sides is accepted")
    func aScreenWithRoomIsAccepted() {
        // When / Then
        #expect(throws: Never.self) { try Screen(width: 400, height: 800) }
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
}
