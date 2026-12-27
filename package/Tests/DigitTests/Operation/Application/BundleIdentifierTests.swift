//
//  BundleIdentifierTests.swift
//  DigitTests
//
//  Created by JSilver on 12/24/26.
//

@testable import Digit
import Testing

@Suite("An application is named by some text")
struct BundleIdentifierTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("every operation on an application refuses one with no name, and takes one with a name")
    func anEmptyNameIsRefused() {
        // Given
        let operators: [(String) throws -> any Operator] = [
            { name in try UninstallAppOperator(bundleID: name) },
            { name in try LaunchAppOperator(bundleID: name) },
            { name in try ActivateAppOperator(bundleID: name) },
            { name in try TerminateAppOperator(bundleID: name) },
            { name in try AppStateOperator(bundleID: name) },
            { name in try AppContainerOperator(bundleID: name) },
            { name in try AppGroupsOperator(bundleID: name) },
            { name in try PushNotificationOperator(bundleID: name, payload: #"{"aps":{}}"#) },
            { name in try SetPrivacyOperator(decision: .grant, bundleID: name, services: [.photos]) },
            { name in try SetPrivacyOperator(decision: .reset, bundleID: name, services: [.photos]) }
        ]
        
        for sut in operators {
            // When
            let refusal = #expect(throws: DigitError.self) { _ = try sut("") }
            
            // Then
            #expect(refusal?.refusesArgument == true)
            #expect(throws: Never.self) { _ = try sut("com.example") }
        }
    }
    
    // MARK: - Public
    // MARK: - Private
}
