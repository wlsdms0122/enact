//
//  Element+Simulator.swift
//  Digit
//
//  Created by JSilver on 8/16/26.
//

import FBSimulatorAX
import Foundation

extension Element {
    init(_ element: AccessibilityDocumentElement, springBoardFrames: SpringBoardFrames? = nil) {
        let given = element.frame ?? nil
        let read = Frame.read(x: given?.x, y: given?.y, width: given?.width, height: given?.height)
        let traits = (element.traits ?? nil) ?? []
        var names: Set<String> = []
        let actions = ((element.customActions ?? nil) ?? []).filter { name in !name.isEmpty && names.insert(name).inserted }
        let said = { (text: String?) in text?.isEmpty == false ? text : nil }
        
        self.init(
            id: element.identifier ?? nil,
            label: (element.label ?? nil) ?? (element.title ?? nil),
            value: (element.value ?? nil)?.text,
            role: Role(traits: traits, type: element.type ?? nil),
            frame: read.map { read in springBoardFrames?.frame(read, of: element) ?? read } ?? .nowhere,
            enabled: (element.enabled ?? nil) ?? true,
            // A simulator says that an element is selected or open. Of one that is not it
            // says what it says of one that cannot be.
            selected: traits.contains("Selected") ? true : nil,
            expanded: (element.expanded ?? nil) == true ? true : nil,
            placeholder: said(element.placeholder ?? nil),
            help: said(element.help ?? nil),
            actions: actions,
            children: (element.children ?? []).map { child in Element(child, springBoardFrames: springBoardFrames) }
        )
    }
}
