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
        
        self.init(
            id: element.identifier ?? nil,
            label: (element.label ?? nil) ?? (element.title ?? nil),
            value: (element.value ?? nil)?.text,
            role: Role(traits: (element.traits ?? nil) ?? [], type: element.type ?? nil),
            frame: read.map { read in springBoardFrames?.frame(read, of: element) ?? read } ?? .nowhere,
            enabled: (element.enabled ?? nil) ?? true,
            actions: (element.customActions ?? nil) ?? [],
            children: (element.children ?? []).map { child in Element(child, springBoardFrames: springBoardFrames) }
        )
    }
}
