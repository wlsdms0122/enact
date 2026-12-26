//
//  MacWindowServer.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import CoreGraphics
import Foundation

struct MacWindowServer: WindowServer {
    // MARK: - Property
    var isLocked: Bool {
        let session = CGSessionCopyCurrentDictionary() as? [String: Any]
        
        return session?["CGSSessionScreenIsLocked"] as? Bool ?? false
    }
    
    // MARK: - Initializer
    // MARK: - Public
    func windows() throws -> [ServerWindow] {
        let shown = try read(.optionOnScreenOnly, isShown: true)
        let numbers = Set(shown.map(\.number))
        
        return shown + (try read(.optionAll, isShown: false)).filter { window in !numbers.contains(window.number) }
    }
    
    func isThere(_ window: Int) throws -> Bool { try !MacPrivate().spaces(of: window).isEmpty }
    
    // MARK: - Private
    private func read(_ option: CGWindowListOption, isShown: Bool) throws -> [ServerWindow] {
        guard let windows = CGWindowListCopyWindowInfo(option, kCGNullWindowID) as? [[String: Any]] else {
            throw DigitError.unreadableOutput(of: "the windows of the Mac", reason: "macOS gave no list of them")
        }
        
        return windows.compactMap { window in
            guard let number = window[kCGWindowNumber as String] as? Int,
                let process = window[kCGWindowOwnerPID as String] as? Int32,
                let bounds = window[kCGWindowBounds as String] as? NSDictionary,
                let frame = CGRect(dictionaryRepresentation: bounds)
            else {
                return nil
            }
            
            return ServerWindow(number: number, process: process, frame: Element.Frame(frame), isShown: isShown)
        }
    }
}
