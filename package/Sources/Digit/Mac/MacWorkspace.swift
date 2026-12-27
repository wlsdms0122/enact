//
//  MacWorkspace.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import AppKit
import Foundation

struct MacWorkspace: Workspace {
    // MARK: - Property
    private let macPrivate = MacPrivate()
    
    // MARK: - Initializer
    // MARK: - Public
    func processes(of bundleID: String) -> [RunningProcess] {
        NSRunningApplication.runningApplications(withBundleIdentifier: bundleID)
            .filter { application in !application.isTerminated }
            .map { application in
                RunningProcess(identifier: application.processIdentifier, launched: application.launchDate)
            }
    }
    
    func bundleID(of process: Int32) -> String? {
        NSRunningApplication(processIdentifier: process)?.bundleIdentifier
    }
    
    func frontProcess() throws -> Int32 {
        try macPrivate.frontProcess()
    }
    
    func isRunning(_ process: Int32) -> Bool {
        kill(process, 0) == 0 || errno == EPERM
    }
    
    func quit(_ process: Int32) {
        NSRunningApplication(processIdentifier: process)?.terminate()
    }
    
    func location(of bundleID: String) -> URL? {
        NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID)
    }
    
    func location(ofProcess process: Int32) -> URL? {
        NSRunningApplication(processIdentifier: process)?.bundleURL
    }
    
    func launch(_ application: URL, with launch: AppLaunch) async throws -> Int32 {
        let configuration = configuration(isActivating: launch.isActivating)
        
        configuration.arguments = launch.arguments
        configuration.environment = launch.environment
        configuration.createsNewApplicationInstance = launch.isNew
        
        return try await NSWorkspace.shared.openApplication(at: application, configuration: configuration)
            .processIdentifier
    }
    
    func bringForward(_ process: Int32) throws {
        try macPrivate.bringForward(process)
    }
    
    func open(_ url: URL) async throws {
        _ = try await NSWorkspace.shared.open(url, configuration: configuration(isActivating: false))
    }
    
    // MARK: - Private
    /// A failure is the caller's to be told of, and not a window over the person's work.
    private func configuration(isActivating: Bool) -> NSWorkspace.OpenConfiguration {
        let configuration = NSWorkspace.OpenConfiguration()
        
        configuration.activates = isActivating
        configuration.addsToRecentItems = false
        configuration.promptsUserIfNeeded = false
        
        return configuration
    }
}
