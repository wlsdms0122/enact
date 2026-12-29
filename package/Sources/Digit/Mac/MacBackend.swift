//
//  MacBackend.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

final class MacBackend: DeviceBackend {
    // MARK: - Property
    let info: DeviceInfo
    
    var dispatchTable: DispatchTable {
        let finder = WindowFinder(server: server, accessibility: accessibility, workspace: workspace)
        
        return DispatchTable(
            MacObservation(
                finder: finder,
                capture: capture,
                recorder: WindowVideoRecorder(server: server, capture: capture, encoder: encoder)
            ).implementations
                + MacMenu(server: server, accessibility: accessibility, workspace: workspace).implementations
                + MacInput(finder: finder, input: WindowInput(poster: poster)).implementations
                + MacApplication(workspace: workspace).implementations
                + MacPasteboard().implementations
        )
    }
    
    private let server: any WindowServer
    private let accessibility: any AccessibilityProvider
    private let capture: any WindowCapture
    private let encoder: any VideoEncoder
    private let poster: any EventPoster
    private let workspace: any Workspace
    private let permits: @Sendable (Permission) -> Bool
    private let asks: @Sendable (Permission) -> Void
    
    // MARK: - Initializer
    init(
        info: DeviceInfo,
        server: any WindowServer = MacWindowServer(),
        accessibility: any AccessibilityProvider = MacAccessibility(),
        capture: (any WindowCapture)? = nil,
        encoder: any VideoEncoder = MacVideoEncoder(),
        poster: any EventPoster = MacEventPoster(),
        workspace: any Workspace = MacWorkspace(),
        permits: @escaping @Sendable (Permission) -> Bool = { permission in permission.isGranted },
        asks: @escaping @Sendable (Permission) -> Void = { permission in permission.request() }
    ) {
        self.info = info
        self.server = server
        self.accessibility = accessibility
        self.capture = capture ?? MacWindowCapture(udid: info.udid)
        self.encoder = encoder
        self.poster = poster
        self.workspace = workspace
        self.permits = permits
        self.asks = asks
    }
    
    // MARK: - Public
    func supports(_: Operation) async throws -> Bool { true }
    
    func missingPermissions(for operation: Operation) -> [Permission] {
        operation.permissionsOnMac.filter { permission in !permits(permission) }
    }
    
    func isGranted(_ permission: Permission) -> Bool { permits(permission) }
    
    func request(_ permission: Permission) { asks(permission) }
    
    // MARK: - Private
}
