//
//  DeviceSetTests.swift
//  DigitTests
//
//  Created by JSilver on 12/25/26.
//

@testable import Digit
import Foundation
import Testing

@Suite("The device set gathers the devices of every kind")
struct DeviceSetTests {
    private struct Unreachable: Error {}
    
    /// A kind of device that has the devices it is given.
    private struct StubProvider: DeviceProvider {
        // MARK: - Property
        let udids: [String]
        var makes: String?
        var alias: String?
        
        // MARK: - Initializer
        // MARK: - Public
        func recognizes(_ udid: String) -> Bool { udid == alias }
        
        func backends() throws -> [any DeviceBackend] {
            udids.map { udid in TableBackend(udid: udid, implementations: []) }
        }
        
        func backend(named udid: String) throws -> (any DeviceBackend)? {
            let backends = try backends()
            
            return udid == alias ? backends.first : backends.first { backend in backend.info.udid == udid }
        }
        
        func create(named _: String, deviceType _: String, runtime _: String?) throws -> String? { makes }
        
        func clone(udid: String, named _: String) throws -> String? {
            try backend(named: udid).flatMap { _ in makes }
        }
        
        func delete(udid: String) throws -> String? { try backend(named: udid)?.info.udid }
        
        // MARK: - Private
    }
    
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
    
    @Test("a udid no kind has is no device, though the Mac does not tell its own")
    func refusesAnUnknownUdid() {
        // Given
        let sut = DeviceSet(mac: { throw Unreachable() }, simulators: { [] })
        
        // When
        let refusals = [
            #expect(throws: DigitError.self) { _ = try sut.open(udid: "GONE") },
            #expect(throws: DigitError.self) { _ = try sut.clone(udid: "GONE", named: "copy") },
            #expect(throws: DigitError.self) { try sut.delete(udid: "GONE") }
        ]
        
        // Then
        #expect(refusals.map { refusal in refusal?.description } == Array(repeating: "no such device: GONE", count: 3))
    }
    
    @Test("devices are gathered from the kinds in their order, and one is made by the kind that can")
    func gathersTheKinds() throws {
        // Given
        let sut = DeviceSet(providers: [
            StubProvider(udids: ["NONE"]),
            StubProvider(udids: ["ONE", "TWO"], makes: "TWO")
        ])
        
        // When / Then
        #expect(try sut.devices().map(\.udid) == ["NONE", "ONE", "TWO"])
        #expect(try sut.create(named: "new", deviceType: "any", runtime: nil).udid == "TWO")
        #expect(try sut.clone(udid: "ONE", named: "copy").udid == "TWO")
        #expect(throws: DigitError.self) {
            try DeviceSet(providers: []).create(named: "new", deviceType: "any", runtime: nil)
        }
    }
    
    @Test("the kind that recognizes an argument is the only one asked for it")
    func asksTheKindThatRecognizes() throws {
        // Given
        let sut = DeviceSet(providers: [
            SimulatorProvider(simulators: { throw Unreachable() }),
            StubProvider(udids: ["ONE"], alias: "one")
        ])
        
        // When / Then
        #expect(try sut.resolve(udid: "one") == "ONE")
        #expect(throws: Unreachable.self) { try sut.resolve(udid: "ONE") }
    }
    
    // MARK: - Public
    // MARK: - Private
}
