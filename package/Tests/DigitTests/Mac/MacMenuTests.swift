//
//  MacMenuTests.swift
//  DigitTests
//
//  Created by JSilver on 12/25/26.
//

@testable import Digit
import Foundation
import Testing

@Suite("An item of a menu is named by the titles that lead to it")
struct MacMenuTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("the items that open no menu are listed in order, without separators and the Apple menu")
    func listsItems() async throws {
        // Given
        // When
        let items = try await stage().device().run(ListMenuOperator(bundleID: "com.one"))
        
        // Then
        #expect(items == [
            MenuItem(path: ["File", "New"], isEnabled: true, mark: "✓"),
            MenuItem(path: ["File", "Export", "PDF…"], isEnabled: true, mark: nil),
            MenuItem(path: ["File", "Save"], isEnabled: false, mark: nil),
            MenuItem(path: ["File", "New"], isEnabled: true, mark: nil)
        ])
    }
    
    @Test("the item the titles lead to is chosen, the first of two alike")
    func choosesAnItem() async throws {
        // Given
        let stage = stage()
        let sut = stage.device()
        
        // When
        try await sut.run(ChooseMenuOperator(bundleID: "com.one", path: ["File", "Export", "PDF…"]))
        try await sut.run(ChooseMenuOperator(bundleID: "com.one", path: ["File", "New"]))
        
        // Then
        #expect(stage.performed == ["pdf AXPress", "first AXPress"])
    }
    
    @Test("titles that lead to nothing that can be chosen are refused, and nothing is chosen", arguments: [
        ["File", "Print"], ["file", "New"], ["File", "New", "Tab"], ["File", "Export"], ["File"], ["File", "Save"],
        ["Apple", "About This Mac"]
    ])
    func refusesTitles(_ path: [String]) async {
        // Given
        let stage = stage()
        let sut = stage.device()
        
        // When
        let refusal = await #expect(throws: DigitError.self) {
            try await sut.run(ChooseMenuOperator(bundleID: "com.one", path: path))
        }
        
        // Then
        #expect(refusal?.refusesArgument == false)
        #expect(stage.performed.isEmpty)
    }
    
    @Test("no title is the caller's to correct, and an application that is not running and a locked Mac are not")
    func refusesWithoutAnApplication() async {
        // Given
        let stage = stage()
        let sut = stage.device()
        
        // When
        let untitled = #expect(throws: DigitError.self) { try ChooseMenuOperator(bundleID: "com.one", path: []) }
        let absent = await #expect(throws: DigitError.self) { _ = try await sut.run(ListMenuOperator(bundleID: "com.none")) }
        stage.isLocked = true
        let locked = await #expect(throws: DigitError.self) {
            try await sut.run(ChooseMenuOperator(bundleID: "com.one", path: ["File", "New"]))
        }
        
        // Then
        #expect(untitled?.refusesArgument == true)
        #expect(absent?.refusesArgument == false)
        #expect(locked?.refusesArgument == false)
        #expect(stage.performed.isEmpty)
    }
    
    // MARK: - Public
    // MARK: - Private
    private func stage() -> MacStage {
        let stage = MacStage()
        let menu = { (items: [AccessibilityNode]) in [stage.node("AXMenu", children: items)] }
        
        stage.processes = ["com.one": [RunningProcess(identifier: 1, launched: nil)]]
        stage.menuBars[1] = stage.node("AXMenuBar", children: [
            stage.node("AXMenuBarItem", title: "Apple", children: menu([stage.node("AXMenuItem", title: "About This Mac")])),
            stage.node("AXMenuBarItem", title: "File", children: menu([
                stage.node("AXMenuItem", identifier: "first", title: "New", mark: "✓"),
                stage.node("AXMenuItem", title: "", isEnabled: false),
                stage.node("AXMenuItem", title: "Export", children: menu([
                    stage.node("AXMenuItem", identifier: "pdf", title: "PDF…")
                ])),
                stage.node("AXMenuItem", title: "Save", isEnabled: false, mark: ""),
                stage.node("AXMenuItem", identifier: "second", title: "New")
            ]))
        ])
        
        return stage
    }
}
