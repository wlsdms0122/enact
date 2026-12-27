//
//  ExistingFileTests.swift
//  DigitTests
//
//  Created by JSilver on 12/24/26.
//

@testable import Digit
import Foundation
import Testing

@Suite("A file an operation reads is there")
struct ExistingFileTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("every operation that reads a file refuses one that is not there, and takes a file and a bundle", arguments: [
        "/etc/hosts", NSTemporaryDirectory()
    ])
    func aMissingFileIsRefused(_ there: String) {
        // Given
        let operators: [(String) throws -> any Operator] = [
            { path in try InstallAppOperator(path: path) },
            { path in try AddMediaOperator(paths: ["/etc/hosts", path]) },
            { path in try AddCertificateOperator(path: path, root: false) }
        ]
        
        for sut in operators {
            // When
            let refusal = #expect(throws: DigitError.self) { _ = try sut("/no/such/file") }
            
            // Then
            #expect(refusal?.refusesArgument == true)
            #expect(throws: Never.self) { _ = try sut(there) }
        }
    }
    
    // MARK: - Public
    // MARK: - Private
}
