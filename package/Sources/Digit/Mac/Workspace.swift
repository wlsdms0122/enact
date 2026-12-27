//
//  Workspace.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

/// The applications of the Mac, running and not.
protocol Workspace: Sendable {
    func processes(of bundleID: String) -> [RunningProcess]
    func bundleID(of process: Int32) -> String?
    func isRunning(_ process: Int32) -> Bool
    
    /// The process of the application in front, which has the person's keys.
    func frontProcess() throws -> Int32
    
    /// Asks it to, as its Quit does, and does not wait.
    func quit(_ process: Int32)
    
    /// Nil where no application has the bundle id.
    func location(of bundleID: String) -> URL?
    
    /// Where the application the process runs is, nil where macOS does not say.
    func location(ofProcess process: Int32) -> URL?
    
    /// The process macOS opened, any of the application's where the launch is not of a new one.
    func launch(_ application: URL, with launch: AppLaunch) async throws -> Int32
    
    func bringForward(_ process: Int32) throws
    func open(_ url: URL) async throws
}
