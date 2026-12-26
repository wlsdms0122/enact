//
//  Role+Mac.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

extension Role {
    private static let macSubroles: [String: Role] = ["AXSecureTextField": .secureField, "AXSwitch": .toggle]
    
    private static let macRoles: [String: Role] = [
        "AXToolbar": .bar,
        "AXButton": .button, "AXMenuButton": .button, "AXMenuItem": .button,
        "AXBrowser": .container, "AXCell": .container, "AXColumn": .container, "AXDrawer": .container,
        "AXGrid": .container, "AXGroup": .container, "AXLayoutArea": .container, "AXLayoutItem": .container,
        "AXList": .container, "AXMenu": .container, "AXOutline": .container, "AXPopover": .container,
        "AXRadioGroup": .container, "AXRow": .container, "AXScrollArea": .container, "AXSheet": .container,
        "AXSplitGroup": .container, "AXTabGroup": .container, "AXTable": .container,
        "AXComboBox": .field, "AXTextArea": .field, "AXTextField": .field,
        "AXHeading": .heading,
        "AXImage": .image,
        "AXLink": .link,
        "AXColorWell": .picker, "AXDateTimeArea": .picker, "AXPopUpButton": .picker,
        "AXBusyIndicator": .progress, "AXLevelIndicator": .progress, "AXProgressIndicator": .progress,
        "AXRelevanceIndicator": .progress,
        "AXScrollBar": .scrollBar,
        "AXSplitter": .separator,
        "AXSlider": .slider,
        "AXIncrementor": .stepper,
        "AXStaticText": .text,
        "AXValueIndicator": .thumb,
        "AXCheckBox": .toggle, "AXDisclosureTriangle": .toggle, "AXRadioButton": .toggle,
        "AXWebArea": .web
    ]
    
    init(macRole role: String?, subrole: String?) {
        self = subrole.flatMap { subrole in Self.macSubroles[subrole] }
            ?? role.flatMap { role in Self.macRoles[role] }
            ?? .unknown
    }
}
