//
//  Element+Accessibility.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

extension Element {
    /// An element placed from the top left of the window it is in.
    init(_ node: AccessibilityNode, in window: Frame) {
        let given = { (text: String?) in text?.isEmpty == false ? text : nil }
        
        self.init(
            id: given(node.identifier),
            label: given(node.description) ?? given(node.title),
            value: node.value,
            role: Role(macRole: node.role, subrole: node.subrole),
            frame: node.frame.map { frame in
                Frame(x: frame.x - window.x, y: frame.y - window.y, width: frame.width, height: frame.height)
            } ?? .nowhere,
            enabled: node.isEnabled,
            selected: node.isSelected,
            expanded: node.isExpanded,
            placeholder: given(node.placeholder),
            help: given(node.help),
            mark: given(node.mark),
            actions: AccessibilityAction.offered(as: node.actions).map(\.word),
            children: node.children.map { child in Element(child, in: window) }
        )
    }
}
