//
//  MenuBar.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

/// The menus of one application, without the Apple menu, which is the Mac's.
struct MenuBar {
    // MARK: - Property
    /// Each item that opens no other menu, in the order the menus give them.
    var items: [MenuItem] {
        menus.flatMap { menu in items(of: menu, at: []) }
    }
    
    private let menus: [AccessibilityNode]
    
    // MARK: - Initializer
    init(_ menuBar: AccessibilityNode?) {
        let menus = menuBar?.children ?? []
        
        self.menus = menus.first?.title == "Apple" ? Array(menus.dropFirst()) : menus
    }
    
    // MARK: - Public
    /// The item the titles lead to, refused where it cannot be chosen. Of two with one title
    /// in a menu it is the first.
    func item(at path: [String]) throws -> AccessibilityNode {
        var inside: [AccessibilityNode]? = menus
        var found: AccessibilityNode?
        
        for title in path {
            guard let next = inside?.first(where: { item in item.title == title }) else {
                throw DigitError.noSuchMenuItem(path: path, reason: "no item is at these titles")
            }
            
            found = next
            inside = opened(by: next)
        }
        
        guard let found, inside == nil else {
            throw DigitError.noSuchMenuItem(path: path, reason: "it opens another menu")
        }
        
        guard found.isEnabled else { throw DigitError.noSuchMenuItem(path: path, reason: "it is not enabled") }
        
        return found
    }
    
    // MARK: - Private
    /// A separator has no title.
    private func items(of item: AccessibilityNode, at path: [String]) -> [MenuItem] {
        guard let title = item.title, !title.isEmpty else { return [] }
        
        let path = path + [title]
        
        guard let opened = opened(by: item) else {
            return path.count > 1 ? [MenuItem(path: path, isEnabled: item.isEnabled, mark: mark(of: item))] : []
        }
        
        return opened.flatMap { item in items(of: item, at: path) }
    }
    
    private func mark(of item: AccessibilityNode) -> String? {
        item.mark?.isEmpty == false ? item.mark : nil
    }
    
    /// What the menu of an item holds, nil for one that opens none.
    private func opened(by item: AccessibilityNode) -> [AccessibilityNode]? {
        item.children.first { child in child.role == "AXMenu" }?.children
    }
}
