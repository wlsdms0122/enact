//
//  WindowedOperatorTests.swift
//  DigitTests
//
//  Created by JSilver on 12/25/26.
//

@testable import Digit
import Foundation
import Testing

@Suite("An operation of the screen names a window on a Mac and none on a simulator")
struct WindowedOperatorTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("a window named where there is none, or left out where there is, is the caller's to correct", arguments: [
        (DeviceKind.simulator, nil, false),
        (.simulator, 7, true),
        (.mac, 7, false),
        (.mac, nil, true)
    ] as [(DeviceKind, Int?, Bool)])
    func fitsItsDevice(_ kind: DeviceKind, _ window: Int?, _ isRefused: Bool) async throws {
        // Given
        let sut = Device(
            backend: TableBackend(
                kind: kind,
                implementations: [.perform { (_: DescribeScreenOperator) in try Screen(width: 1, height: 1) }]
            )
        )
        
        // When
        let answer = await Task { try await sut.run(DescribeScreenOperator(window: window)) }.result
        
        // Then
        switch answer {
        case .success:
            #expect(!isRefused)
        
        case let .failure(error):
            #expect(isRefused)
            #expect((error as? DigitError)?.refusesArgument == true)
        }
    }
    
    // MARK: - Public
    // MARK: - Private
}
