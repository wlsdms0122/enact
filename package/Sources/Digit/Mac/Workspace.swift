//
//  Workspace.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

// The applications of the Mac, running and not.
protocol Workspace: Sendable {
    // The process of the application in front, which has the person's keys.
    var frontProcess: Int32? { get throws }
    
    func processes(of bundleID: String) -> [RunningProcess]
    func bundleID(of process: Int32) -> String?
    func isRunning(_ process: Int32) -> Bool
    
    // Asks it to, as its Quit does, and does not wait.
    func quit(_ process: Int32)
    
    // Nil where no application has the bundle id.
    func location(of bundleID: String) -> URL?
    
    func launch(_ application: URL, with launch: AppLaunch) async throws -> Int32
    func open(_ url: URL) async throws
}
