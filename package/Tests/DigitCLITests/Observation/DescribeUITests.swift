//
//  DescribeUITests.swift
//  DigitCLITests
//
//  Created by JSilver on 12/24/26.
//

import Foundation
import Testing
@testable import Digit
@testable import DigitCLI

@Suite("The plain form of the tree has a line for every element")
struct DescribeUITests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("an element is shown however far off the screen it is", arguments: [1e19, -1e300, Double.greatestFiniteMagnitude])
    func aFarElementIsShown(_ x: Double) throws {
        // Given
        let element = Element(label: "Far", role: .button, frame: Element.Frame(x: x, y: 10, width: x, height: 40))
        let sut = try DescribeUI.parse(["--udid", "STUB"])
        
        // When / Then
        #expect(throws: Never.self) { try sut.show([element]) }
    }
    
    // MARK: - Private
}
