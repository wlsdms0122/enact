//
//  Operation+Permission.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

extension Operation {
    // What the person at a Mac has to have permitted for it.
    var permissionsOnMac: [Permission] {
        switch self {
        case .listWindows, .describeUI, .describeScreen, .listMenu, .chooseMenu, .click, .dragPointer, .scroll,
            .pressKey, .insertText, .performAction:
            [.accessibility]
        
        case .screenshot, .recordVideo, .streamVideo:
            [.accessibility, .screenRecording]
        
        default:
            []
        }
    }
}
