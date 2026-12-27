//
//  DeviceSetTests.swift
//  DigitTests
//
//  Created by JSilver on 12/25/26.
//

@testable import Digit
import Foundation
import Testing

@Suite("The device set holds the simulators and the Mac")
struct DeviceSetTests {
    private struct Unreachable: Error {}
    
    // MARK: - Property
    private static let mac = DeviceInfo(kind: .mac, udid: "4C4C-MAC", name: "Studio", osVersion: "macOS 27.2", state: .booted)
    
    // MARK: - Initializer
    // MARK: - Test
    @Test("the Mac is listed after the simulators, and each says what it is")
    func listsTheMac() throws {
        // Given
        let sut = DeviceSet(mac: { Self.mac }, simulators: { [TableBackend(implementations: [])] })
        
        // When
        let devices = try sut.devices()
        let json = try JSONSerialization.jsonObject(with: JSONEncoder().encode(devices)) as? [[String: Any]]
        
        // Then
        #expect(devices.map(\.udid) == ["STUB", "4C4C-MAC"])
        #expect(json?.map { device in device["kind"] as? String } == ["simulator", "mac"])
    }
    
    @Test("the Mac is named by its alias and by its udid, without reaching for a simulator", arguments: ["mac", "4C4C-MAC"])
    func namesTheMac(_ udid: String) throws {
        // Given
        let sut = DeviceSet(mac: { Self.mac }, simulators: { throw Unreachable() })
        
        // When / Then
        #expect(sut.isMac(udid))
        #expect(try sut.resolve(udid: udid) == "4C4C-MAC")
        #expect(try sut.open(udid: udid).info.kind == .mac)
    }
    
    @Test("booted names the one simulator that is booted, whatever the Mac is")
    func bootedIsASimulator() throws {
        // Given
        let one = DeviceSet(mac: { Self.mac }, simulators: { [TableBackend(implementations: [])] })
        let none = DeviceSet(mac: { Self.mac }, simulators: { [] })
        
        // When / Then
        #expect(try one.resolve(udid: "booted") == "STUB")
        #expect(throws: DigitError.self) { try none.resolve(udid: "booted") }
    }
    
    @Test("a simulator is known where the Mac does not tell its own udid")
    func aSimulatorNeedsNoMac() throws {
        // Given
        let sut = DeviceSet(mac: { throw Unreachable() }, simulators: { [TableBackend(implementations: [])] })
        
        // When / Then
        #expect(try sut.resolve(udid: "STUB") == "STUB")
    }
    
    @Test("the Mac is neither cloned nor deleted, which is the caller's to correct", arguments: ["mac", "4C4C-MAC"])
    func keepsTheMac(_ udid: String) {
        // Given
        let sut = DeviceSet(mac: { Self.mac }, simulators: { throw Unreachable() })
        
        // When
        let refusals = [
            #expect(throws: DigitError.self) { _ = try sut.clone(udid: udid, named: "copy") },
            #expect(throws: DigitError.self) { try sut.delete(udid: udid) }
        ]
        
        // Then
        #expect(refusals.allSatisfy { refusal in refusal?.refusesArgument == true })
    }
    
    // MARK: - Public
    // MARK: - Private
}
