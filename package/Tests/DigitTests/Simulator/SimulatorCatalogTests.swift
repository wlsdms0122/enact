//
//  SimulatorCatalogTests.swift
//  DigitTests
//
//  Created by JSilver on 12/28/26.
//

@testable import Digit
import Foundation
import Testing

@Suite("What a simulator can be made of is told where simctl does not know what was named")
struct SimulatorCatalogTests {
    // MARK: - Property
    private let listed = """
        {"devicetypes": [{"name": "iPhone 17 Pro"}, {"name": "iPad mini"}],
         "runtimes": [{"name": "iOS 27.2"}, {"name": "iOS 27.2"}]}
        """
    
    // MARK: - Initializer
    // MARK: - Test
    @Test("a name simctl does not know is refused with the ones there are, each once", arguments: [
        (
            "iPhone 99", nil, "Invalid device type: iPhone 99",
            "no device type is named 'iPhone 99'. There are: iPad mini, iPhone 17 Pro"
        ),
        ("iPad mini", "iOS99", "Invalid runtime: iOS99", "no runtime is named 'iOS99'. There are: iOS 27.2")
    ])
    func refusesWhatThereIsNot(deviceType: String, runtime: String?, complaint: String, said: String) throws {
        // Given
        let sut = try SimulatorCatalog(decoding: listed)
        
        // When
        let refusal = sut.refusal(of: deviceType, on: runtime, asToldBy: complaint)
        
        // Then
        #expect(refusal?.description == said)
        #expect(refusal?.refusesArgument == true)
    }
    
    @Test("a name simctl knew is not called unknown, however it is spelled")
    func leavesOtherFailures() throws {
        // Given
        let sut = try SimulatorCatalog(decoding: listed)
        
        // When
        let refusal = sut.refusal(of: "iPhone X", on: "iOS27", asToldBy: "Incompatible device")
        
        // Then
        #expect(refusal == nil)
    }
    
    // MARK: - Public
    // MARK: - Private
}
