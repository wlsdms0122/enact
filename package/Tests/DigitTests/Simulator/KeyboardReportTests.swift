//
//  KeyboardReportTests.swift
//  DigitTests
//
//  Created by JSilver on 12/23/26.
//

@testable import Digit
import Foundation
import Testing

@Suite("A keyboard's report has a bit for each key that is down")
struct KeyboardReportTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test(
        "each key sets its own bit after the report's id",
        arguments: [
            ([], [:]),
            ([4], [1: 0x10]),
            ([0x39], [8: 0x02]),
            ([4, 5, 11], [1: 0x30, 2: 0x08]),
            ([4, 0xE1], [1: 0x10, 29: 0x02]),
            ([0xE7], [29: 0x80])
        ] as [(Set<UInt32>, [Int: UInt8])]
    )
    func keySetsItsBit(_ keys: Set<UInt32>, _ bits: [Int: UInt8]) {
        // Given
        let sut = KeyboardReport(keys: keys)
        var expected = Data(count: 38)
        
        expected[0] = 1
        
        for (byte, value) in bits { expected[byte] = value }
        
        // When
        let data = sut.data
        
        // Then
        #expect(data == expected)
    }
    
    // MARK: - Public
    // MARK: - Private
}
