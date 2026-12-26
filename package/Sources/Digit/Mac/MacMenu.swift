//
//  MacMenu.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

struct MacMenu {
    // MARK: - Property
    var implementations: [Implementation] {
        [
            .perform(listMenu),
            .perform(chooseMenu)
        ]
    }
    
    private let server: any WindowServer
    private let accessibility: any AccessibilityProvider
    private let workspace: any Workspace
    
    // MARK: - Initializer
    init(server: any WindowServer, accessibility: any AccessibilityProvider, workspace: any Workspace) {
        self.server = server
        self.accessibility = accessibility
        self.workspace = workspace
    }
    
    // MARK: - Public
    // MARK: - Private
    private func listMenu(_ operation: ListMenuOperator) async throws -> [MenuItem] {
        try menuBar(of: operation.bundleID).items
    }
    
    private func chooseMenu(_ operation: ChooseMenuOperator) async throws {
        guard !server.isLocked else { throw DigitError.locked }
        
        try menuBar(of: operation.bundleID).item(at: operation.path).perform(AccessibilityAction.press)
    }
    
    private func menuBar(of bundleID: String) throws -> MenuBar {
        guard let process = workspace.latestProcess(of: bundleID) else {
            throw DigitError.notRunning(bundleID: bundleID)
        }
        
        return MenuBar(try accessibility.menuBar(of: process))
    }
}
