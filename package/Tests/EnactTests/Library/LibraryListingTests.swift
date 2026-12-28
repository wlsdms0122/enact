//
//  LibraryListingTests.swift
//  EnactTests
//
//  Created by JSilver on 12/28/26.
//

@testable import Enact
import Foundation
import Testing

@Suite("The listing of the library says what a scenario can be written with")
struct LibraryListingTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("a procedure is told as it is declared, its defaults and hints among it")
    func tellsAProcedure() throws {
        // Given
        let sut = try LibraryListing()
        
        // When
        let pressed = try #require(sut.only("long_press")?.procedures.first)
        
        // Then
        #expect(pressed.parameters.map(\.name) == ["on", "at", "duration"])
        #expect(pressed.parameters.map(\.type) == ["Enact.Snapshot", "Enact.Point?", "Double"])
        #expect(pressed.parameters.map(\.default) == [nil, nil, "0.5"])
        #expect(pressed.parameters.last?.hint == "seconds the press is held")
        #expect(pressed.returns == nil)
        #expect(pressed.failing == .kinds(["device_refused", "argument_refused", "reference_unfit"]))
        #expect(pressed.description.hasPrefix("Holds a press on a snapshot"))
    }
    
    @Test("a default that is no scalar, and a procedure that fails with anything, are told in one line", arguments: [
        ("press_key", "[]"), ("respond_biometric", "{ case: match }")
    ])
    func spellsADefault(name: String, spelled: String) throws {
        // Given
        let sut = try LibraryListing()
        
        // When / Then
        #expect(sut.only(name)?.procedures.first?.parameters.last?.default == spelled)
        #expect(sut.only("wait_for")?.procedures.first?.failing == .anything)
    }
    
    @Test("what a closure can call is told from what it cannot")
    func tellsConstAndIsolated() throws {
        // Given
        let sut = try LibraryListing()
        
        // When
        let question = try #require(sut.only("displayed_text")?.procedures.first)
        let verb = try #require(sut.only("read_pasteboard")?.procedures.first)
        
        // Then
        #expect(question.isConst && question.isIsolated)
        #expect(!verb.isConst && !verb.isIsolated)
        #expect(!String(decoding: try JSONEncoder().encode(verb), as: UTF8.self).contains("const"))
    }
    
    @Test("the procedures are the public ones alone, in the order of the text")
    func tellsThePublicOnes() throws {
        // Given / When
        let sut = try LibraryListing()
        
        // Then
        #expect(sut.procedures.first?.name == "tap")
        #expect(sut.procedures.contains { procedure in procedure.name == "wheel_toward" } == false)
        #expect(sut.procedures.allSatisfy { procedure in !procedure.description.isEmpty })
    }
    
    @Test("every type a procedure names is among the types")
    func tellsEveryTypeNamed() throws {
        // Given
        let sut = try LibraryListing()
        let names = Set(sut.types.map(\.name))
        
        // When
        let written = sut.procedures.flatMap { procedure in procedure.parameters.map(\.type) + [procedure.returns ?? ""] }
        let mentioned = Set(written.flatMap { type in type.matches(of: /Enact\.\w+/).map { match in String(match.output) } })
        
        // Then
        #expect(!mentioned.isEmpty)
        #expect(mentioned.subtracting(names) == [])
    }
    
    @Test("a struct is its fields, and an enum its cases with what each carries")
    func tellsAType() throws {
        // Given
        let sut = try LibraryListing()
        
        // When
        let point = try #require(sut.only("Enact.Point")?.types.first)
        let direction = try #require(sut.only("Enact.Direction")?.types.first)
        
        // Then
        #expect(point.shape == .fields([LibraryField(name: "x", type: "Double"), LibraryField(name: "y", type: "Double")]))
        #expect(direction.shape == .cases(["down", "left", "right", "up"].map { name in LibraryType.Case(name: name, fields: []) }))
        #expect(String(decoding: try JSONEncoder().encode(LibraryType.Case(name: "up", fields: [])), as: UTF8.self) == #"{"name":"up"}"#)
    }
    
    @Test("one is asked for by its name, a procedure's with the module's before it or without")
    func tellsOneAlone() throws {
        // Given
        let sut = try LibraryListing()
        
        // When / Then
        #expect(sut.only("tap") == sut.only("Enact.tap"))
        #expect(sut.only("tap")?.types == [])
        #expect(sut.only("Enact.Point")?.procedures == [])
        #expect(sut.only("tapp") == nil)
        #expect(sut.only("wheel_toward") == nil)
    }
    
    // MARK: - Public
    // MARK: - Private
}
