//
//  MacStage.swift
//  DigitTests
//
//  Created by JSilver on 12/25/26.
//

@testable import Digit
import Foundation

/// A Mac made of what a test gives it. It keeps what is sent to its windows, and nothing of
/// it reaches the Mac the test runs on.
final class MacStage: @unchecked Sendable {
    // MARK: - Property
    static let info = DeviceInfo(kind: .mac, udid: "MAC", name: "stub", osVersion: "macOS 27.2", state: .booted)
    
    var server: [ServerWindow] = []
    var isLocked = false
    var applications: [Int32: AccessibilityApplication] = [:]
    var menuBars: [Int32: AccessibilityNode] = [:]
    var permitted: Set<Permission> = Set(Permission.allCases)
    var requested: [Permission] = []
    // The process of the application in front, nil where macOS does not say.
    var front: Int32? = 0
    var processes: [String: [RunningProcess]] = [:]
    var locations: [String: URL] = [:]
    var processLocations: [Int32: URL] = [:]
    // The process macOS answers a launch with.
    var answeringProcess: Int32 = 900
    // The processes that do not quit when they are asked to.
    var stubborn: Set<Int32> = []
    var missingFunction: String?
    // What a film of a window is, and what its video is given to. Neither is macOS's.
    var film = StubFilm()
    var encoder = StubEncoder()
    // The windows that were closed while macOS still lists them.
    var closed: Set<Int> = []
    // What happens on the Mac once an event has been sent.
    var reaction: (WindowEvent) -> Void = { _ in }
    
    var sent: [WindowEvent] { lock.withLock { posted.map(\.event) } }
    var targets: [WindowTarget] { lock.withLock { posted.map(\.target) } }
    var performed: [String] { lock.withLock { actions } }
    var launches: [AppLaunch] { lock.withLock { launched.map(\.launch) } }
    var launchLocations: [URL] { lock.withLock { launched.map(\.location) } }
    var broughtForward: [Int32] { lock.withLock { forward } }
    var quits: [Int32] { lock.withLock { asked } }
    
    private let lock = NSLock()
    private var posted: [(event: WindowEvent, target: WindowTarget)] = []
    private var actions: [String] = []
    private var launched: [(location: URL, launch: AppLaunch)] = []
    private var forward: [Int32] = []
    private var asked: [Int32] = []
    
    // MARK: - Initializer
    // MARK: - Public
    func device() -> Device {
        Device(
            backend: MacBackend(
                info: Self.info,
                server: self,
                accessibility: self,
                capture: self,
                encoder: encoder,
                poster: self,
                workspace: self,
                permits: { [self] permission in permitted.contains(permission) },
                asks: { [self] permission in requested.append(permission) }
            )
        )
    }
    
    /// A window of an application, 400 by 300 at 100,50, told by the window server and by
    /// accessibility.
    func add(
        window number: Int,
        of process: Int32,
        title: String? = nil,
        frame: Element.Frame = Element.Frame(x: 100, y: 50, width: 400, height: 300),
        isShown: Bool = true,
        isMinimized: Bool = false,
        isKey: Bool = false,
        isNumbered: Bool = true,
        elements: [AccessibilityNode] = []
    ) {
        let there = applications[process]
        let window = AccessibilityWindow(
            number: isNumbered ? number : nil,
            title: title,
            frame: frame,
            isMinimized: isMinimized,
            isKey: isKey,
            elements: { elements },
            hasSheet: { elements.contains { element in element.role == "AXSheet" } }
        )
        
        server.append(ServerWindow(number: number, process: process, frame: frame, isShown: isShown))
        applications[process] = AccessibilityApplication(
            windows: (there?.windows ?? []) + [window],
            hasKeyWindow: isKey || there?.hasKeyWindow == true
        )
    }
    
    /// Has the application be in front with this as its key window.
    func bringForward(_ process: Int32, keyWindow number: Int) {
        front = process
        makeKey(number, of: process)
    }
    
    func makeKey(_ number: Int, of process: Int32) {
        applications[process] = applications[process].map { application in
            AccessibilityApplication(
                windows: application.windows.map { window in
                    AccessibilityWindow(
                        number: window.number,
                        title: window.title,
                        frame: window.frame,
                        isMinimized: window.isMinimized,
                        isKey: window.number == number,
                        elements: window.elements,
                        hasSheet: window.hasSheet
                    )
                },
                hasKeyWindow: true
            )
        }
    }
    
    func node(
        _ role: String,
        subrole: String? = nil,
        identifier: String? = nil,
        title: String? = nil,
        description: String? = nil,
        value: String? = nil,
        frame: Element.Frame? = nil,
        isEnabled: Bool = true,
        isSelected: Bool? = nil,
        isExpanded: Bool? = nil,
        placeholder: String? = nil,
        help: String? = nil,
        mark: String? = nil,
        actions: [String] = [],
        children: [AccessibilityNode] = []
    ) -> AccessibilityNode {
        AccessibilityNode(
            role: role,
            subrole: subrole,
            identifier: identifier,
            title: title,
            description: description,
            value: value,
            frame: frame,
            isEnabled: isEnabled,
            isSelected: isSelected,
            isExpanded: isExpanded,
            placeholder: placeholder,
            help: help,
            mark: mark,
            actions: actions,
            children: children,
            perform: { [self] action in lock.withLock { self.actions.append("\(identifier ?? title ?? role) \(action)") } }
        )
    }
    
    // MARK: - Private
}

extension MacStage: WindowServer {
    func windows() throws -> [ServerWindow] { server }
    
    func isThere(_ window: Int) throws -> Bool { !closed.contains(window) && server.contains { one in one.number == window } }
}

extension MacStage: AccessibilityProvider {
    func application(_ process: Int32) throws -> AccessibilityApplication {
        guard let application = applications[process] else {
            throw DigitError.unreadableOutput(of: "accessibility tree", reason: "no answer")
        }
        
        return application
    }
    
    func menuBar(of process: Int32) throws -> AccessibilityNode? { menuBars[process] }
}

extension MacStage: WindowCapture {
    func image(of window: Int, as format: ImageFormat) async throws -> Data { Data("\(window) \(format.rawValue)".utf8) }
    
    func film(_: Int, fitting fit: @Sendable (VideoSize) throws -> VideoSize) async throws -> any WindowFilm {
        film.fit(try fit(film.size))
        
        return film
    }
}

extension MacStage: EventPoster {
    func prepare() throws {
        if let missingFunction { throw DigitError.functionMissing(name: missingFunction) }
    }
    
    func post(_ event: WindowEvent, to target: WindowTarget) throws {
        lock.withLock { posted.append((event, target)) }
        reaction(event)
    }
}

extension MacStage: Workspace {
    func processes(of bundleID: String) -> [RunningProcess] {
        (processes[bundleID] ?? []).filter { process in isRunning(process.identifier) }
    }
    
    func bundleID(of process: Int32) -> String? {
        processes.first { _, running in running.contains { one in one.identifier == process } }?.key
    }
    
    func frontProcess() throws -> Int32 {
        guard let front else { throw DigitError.unreadableOutput(of: "the application in front", reason: "stub") }
        
        return front
    }
    
    func isRunning(_ process: Int32) -> Bool {
        lock.withLock { !asked.contains(process) || stubborn.contains(process) }
    }
    
    func quit(_ process: Int32) { lock.withLock { asked.append(process) } }
    
    func location(of bundleID: String) -> URL? { locations[bundleID] }
    
    func location(ofProcess process: Int32) -> URL? { processLocations[process] }
    
    func launch(_ application: URL, with launch: AppLaunch) async throws -> Int32 {
        lock.withLock {
            launched.append((application, launch))
            
            return answeringProcess
        }
    }
    
    func bringForward(_ process: Int32) throws { lock.withLock { forward.append(process) } }
    
    func open(_: URL) async throws {}
}
