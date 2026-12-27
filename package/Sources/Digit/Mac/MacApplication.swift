//
//  MacApplication.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

struct MacApplication {
    // MARK: - Property
    private static let quitLimit: Duration = .seconds(10)
    private static let quitPollInterval: Duration = .milliseconds(100)
    
    var implementations: [Implementation] {
        [
            .perform(launchApp),
            .perform(activateApp),
            .perform(terminateApp),
            .perform(appState),
            .perform(listApps),
            .perform(openURL)
        ]
    }
    
    private let workspace: any Workspace
    private let apps: InstalledAppReader
    private let quitLimit: Duration
    
    // MARK: - Initializer
    init(
        workspace: any Workspace,
        apps: InstalledAppReader = InstalledAppReader(),
        quitLimit: Duration = Self.quitLimit
    ) {
        self.workspace = workspace
        self.apps = apps
        self.quitLimit = quitLimit
    }
    
    // MARK: - Public
    // MARK: - Private
    private func launchApp(_ operation: LaunchAppOperator) async throws -> Int32 {
        let application = try location(of: operation.bundleID, for: .launchApp)
        
        try await quit(operation.bundleID, for: .launchApp)
        
        return try await workspace.launch(
            application,
            with: AppLaunch(
                arguments: operation.launchArguments,
                environment: operation.environment,
                isActivating: false,
                isNew: true
            )
        )
    }
    
    /// Of several processes macOS can open another than the one launched last, which is then
    /// brought forward by itself.
    private func activateApp(_ operation: ActivateAppOperator) async throws -> Int32 {
        let latest = workspace.latestProcess(of: operation.bundleID)
        let opened = try await workspace.launch(
            latest.flatMap(workspace.location(ofProcess:)) ?? location(of: operation.bundleID, for: .activateApp),
            with: AppLaunch(arguments: [], environment: [:], isActivating: true, isNew: false)
        )
        
        guard let latest, latest != opened else { return opened }
        
        try workspace.bringForward(latest)
        
        return latest
    }
    
    private func terminateApp(_ operation: TerminateAppOperator) async throws {
        try await quit(operation.bundleID, for: .terminateApp)
    }
    
    private func appState(_ operation: AppStateOperator) async throws -> AppState {
        guard let process = workspace.latestProcess(of: operation.bundleID) else { return .notRunning }
        
        return try workspace.frontProcess() == process ? .foreground : .background
    }
    
    private func listApps(_: ListAppsOperator) async throws -> [InstalledApp] {
        apps.apps()
    }
    
    private func openURL(_ operation: OpenURLOperator) async throws {
        try await workspace.open(operation.url)
    }
    
    private func location(of bundleID: String, for operation: Operation) throws -> URL {
        guard let location = workspace.location(of: bundleID) else {
            throw DigitError.commandFailed(command: operation.rawValue, message: "no application is \(bundleID)")
        }
        
        return location
    }
    
    /// Every process of it, each asked at once. One that does not quit is left running.
    private func quit(_ bundleID: String, for operation: Operation) async throws {
        let processes = workspace.processes(of: bundleID).map(\.identifier)
        let deadline = ContinuousClock.now + quitLimit
        
        processes.forEach(workspace.quit)
        
        while processes.contains(where: workspace.isRunning) {
            guard ContinuousClock.now < deadline else {
                throw DigitError.commandFailed(
                    command: operation.rawValue,
                    message: "\(bundleID) was asked to quit and is still running after \(quitLimit)"
                )
            }
            
            try await Task.sleep(for: Self.quitPollInterval)
        }
    }
}
