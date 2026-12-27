//
//  OpenURLOperatorTests.swift
//  DigitTests
//
//  Created by JSilver on 12/24/26.
//

@testable import Digit
import Foundation
import Testing

@Suite("What is opened is a URL with a scheme")
struct OpenURLOperatorTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("a web page and a deep link are taken as they are written", arguments: [
        "https://example.com/a?b=c", "myapp://home", "mailto:someone@example.com"
    ])
    func aURLIsTaken(_ text: String) throws {
        // Given
        // When
        let sut = try OpenURLOperator(text)
        
        // Then
        #expect(sut.url.absoluteString == text)
        #expect(try OpenURLOperator(try #require(URL(string: text))).url == sut.url)
    }
    
    @Test("a text that names nothing to open is refused as the argument's fault", arguments: [
        "", " ", "hello", "not a url", "example.com/page", "//example.com"
    ])
    func aTextWithNoSchemeIsRefused(_ text: String) {
        // Given
        // When
        let refusal = #expect(throws: DigitError.self) { _ = try OpenURLOperator(text) }
        
        // Then
        #expect(refusal?.refusesArgument == true)
    }
    
    // MARK: - Public
    // MARK: - Private
}
