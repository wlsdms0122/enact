//
//  InstalledAppReader.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

/// The applications in some folders, at any depth and none that is inside another.
struct InstalledAppReader: Sendable {
    // MARK: - Property
    private let folders: [URL]
    
    // MARK: - Initializer
    init(folders: [URL]) {
        self.folders = folders
    }
    
    init() {
        self.init(folders: [
            URL(fileURLWithPath: "/Applications", isDirectory: true),
            URL(fileURLWithPath: "/System/Applications", isDirectory: true),
            FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Applications", isDirectory: true)
        ])
    }
    
    // MARK: - Public
    func apps() -> [InstalledApp] {
        folders.flatMap(apps)
    }
    
    // MARK: - Private
    private func apps(in folder: URL) -> [InstalledApp] {
        let keys: Set<URLResourceKey> = [.isDirectoryKey, .isSymbolicLinkKey]
        let entries = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: Array(keys))) ?? []
        
        return entries.sorted { one, other in one.path < other.path }.flatMap { entry -> [InstalledApp] in
            if entry.pathExtension == "app" { return app(at: entry).map { app in [app] } ?? [] }
            
            // A link to a folder can lead back to one it is in.
            guard let values = try? entry.resourceValues(forKeys: keys),
                values.isDirectory == true,
                values.isSymbolicLink != true
            else {
                return []
            }
            
            return apps(in: entry)
        }
    }
    
    /// Nil for one with no bundle id, which no operation could name.
    private func app(at location: URL) -> InstalledApp? {
        guard let bundle = Bundle(url: location), let bundleID = bundle.bundleIdentifier else { return nil }
        
        let name = ["CFBundleDisplayName", "CFBundleName"].lazy
            .compactMap { key in bundle.infoDictionary?[key] as? String }
            .first { name in !name.isEmpty }
        
        let isOfSystem = location.resolvingSymlinksInPath().path.hasPrefix("/System/")
        
        return InstalledApp(
            bundleID: bundleID,
            name: name ?? location.deletingPathExtension().lastPathComponent,
            bundlePath: location.path,
            dataContainer: nil,
            installKind: isOfSystem ? .system : .user
        )
    }
}
