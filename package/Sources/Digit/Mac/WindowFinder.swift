//
//  WindowFinder.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

/// The windows of the Mac, each told by the window server and by accessibility as one. While
/// the Mac is locked accessibility gives none, and asking for them is refused.
struct WindowFinder: Sendable {
    // MARK: - Property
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
    /// The windows of the application, or of every one, the shown first from the front to
    /// the back and the others by their numbers. Of every one, an application that does not
    /// answer is left out.
    func windows(of bundleID: String?) throws -> [Window] {
        let drawn = try drawn()
        let processes = bundleID.map { bundleID in Set(workspace.processes(of: bundleID).map(\.identifier)) }
        let front = try workspace.frontProcess()
        let owners = Set(drawn.map(\.process)).filter { process in processes?.contains(process) ?? true }
        let found = try owners.flatMap { process in
            do {
                return try windows(of: process, among: drawn, front: front)
            } catch is DigitError where bundleID == nil {
                return []
            }
        }
        let order = Dictionary(uniqueKeysWithValues: drawn.enumerated().map { index, window in (window.number, index) })
        
        return found
            .sorted { one, other in
                switch (one.isShown, other.isShown) {
                case (true, true):
                    order[one.number, default: 0] < order[other.number, default: 0]
                
                case (false, false):
                    one.number < other.number
                
                case let (isShown, _):
                    isShown
                }
            }
            .map { window in
                Window(
                    number: window.number,
                    bundleID: workspace.bundleID(of: window.process),
                    title: window.title?.isEmpty == false ? window.title : nil,
                    frame: window.frame,
                    isMinimized: window.isMinimized,
                    isShown: window.isShown,
                    isKeyWindow: window.isKey
                )
            }
    }
    
    func window(_ number: Int) throws -> FoundWindow {
        let drawn = try drawn()
        
        guard let known = drawn.first(where: { window in window.number == number }) else {
            throw DigitError.noSuchWindow(number)
        }
        
        let own = try windows(of: known.process, among: drawn, front: workspace.frontProcess())
        
        guard let found = own.first(where: { window in window.number == number }) else {
            // What is shown is not on another Space. It is no window, as an open menu is none.
            throw known.isShown ? DigitError.noSuchWindow(number) : DigitError.windowOutOfReach(number)
        }
        
        return found
    }
    
    /// Where the person's keys go now. The application is asked only while it is in front.
    func keyboard(of target: WindowTarget) throws -> FoundWindow.Keyboard {
        guard !server.isLocked else { return .locked }
        guard try workspace.frontProcess() == target.process else { return .elsewhere }
        
        return try window(target.window).keyboard
    }
    
    // MARK: - Private
    private func drawn() throws -> [ServerWindow] {
        guard !server.isLocked else { throw DigitError.locked }
        
        return try server.windows()
    }
    
    private func windows(
        of process: Int32,
        among drawn: [ServerWindow],
        front: Int32
    ) throws -> [FoundWindow] {
        let own = drawn.filter { window in window.process == process }
        let application = try accessibility.application(process)
        
        return try application.windows.compactMap { window in
            guard let match = try match(window, among: own) else { return nil }
            
            let keyboard: FoundWindow.Keyboard =
                if front != process { .elsewhere }
                else if !application.hasKeyWindow { .nowhere }
                else if window.isKey { .here }
                else { .inSibling }
            
            return FoundWindow(
                number: match.number,
                process: process,
                title: window.title,
                frame: window.frame ?? match.frame,
                isMinimized: window.isMinimized,
                isShown: match.isShown && !window.isMinimized,
                isKey: window.isKey,
                keyboard: keyboard,
                elements: window.elements,
                hasSheet: window.hasSheet
            )
        }
    }
    
    /// The window of the window server that accessibility gives as this one: by the number
    /// where macOS tells it, and by where it stands where it does not. Nil for one that was
    /// opened after the window server was read.
    private func match(_ window: AccessibilityWindow, among own: [ServerWindow]) throws -> ServerWindow? {
        if let number = window.number {
            return own.first { candidate in candidate.number == number }
        }
        
        let standing = own.filter { candidate in candidate.frame == window.frame }
        
        guard standing.count < 2 else {
            throw DigitError.unreadableOutput(
                of: "the windows of the Mac",
                reason: "windows \(standing.map { window in "\(window.number)" }.joined(separator: ", ")) of one "
                    + "application stand in one place, and macOS does not tell them apart"
            )
        }
        
        return standing.first
    }
}
