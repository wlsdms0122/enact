//
//  NegativeCoordinateTests.swift
//  DigitCLITests
//
//  Created by JSilver on 12/24/26.
//

@testable import Digit
@testable import DigitCLI
import Foundation
import Testing

@Suite("A coordinate below zero is written as any other")
struct NegativeCoordinateTests {
    // MARK: - Property
    private let sut = SessionInterpreter(udid: "UDID")
    
    // MARK: - Initializer
    // MARK: - Test
    @Test("each option that takes a coordinate takes one below zero", arguments: [
        "set-location --latitude 1 --longitude -151.2093",
        "set-location --waypoint -33.8,151.2 --waypoint -33.9,151.3",
        "tap --point -5,400",
        "long-press --point -5,400",
        "touch --phase down --point -5,400",
        "touch --phase down --point 5,400 --second-point -5,400",
        "swipe --from -5,400 --to 300,400",
        "drag --from 5,400 --to -5,400",
        "two-finger-drag --from -1,2 --to -3,4 --second-from -5,6 --second-to -7,8",
        "gesture --from -1,2 --step -3,4,0.5 --step 0.2",
        "move-slider --frame -20,100,330,40 --from 0 --to 1",
        "describe-ui --point -1,2"
    ])
    func aCoordinateBelowZeroIsRead(_ line: String) {
        // Given
        // When / Then
        #expect(throws: Never.self) { _ = try sut.command(Data(line.utf8)) }
    }
    
    @Test("it is the coordinate written")
    func itIsTheCoordinateWritten() throws {
        // Given
        // When
        let command = try sut.command(Data("set-location --latitude -33.8688 --longitude 151.2093".utf8))
        
        // Then
        let location = try #require(command as? SetLocation)
        
        #expect(location.latitude == -33.8688)
        #expect(location.longitude == 151.2093)
    }
    
    // MARK: - Public
    // MARK: - Private
}
