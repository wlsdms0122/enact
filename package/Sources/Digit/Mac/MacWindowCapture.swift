//
//  MacWindowCapture.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation
@preconcurrency import ScreenCaptureKit

struct MacWindowCapture: WindowCapture {
    // MARK: - Property
    private static let limit = TimeLimit(
        .seconds(10),
        error: DigitError.unreadableOutput(of: "the windows macOS captures", reason: "macOS did not answer in time")
    )
    
    private let udid: String
    private let lock: DeviceLock
    private let tool = ScreenCaptureTool()
    
    // MARK: - Initializer
    init(udid: String, lock: DeviceLock = DeviceLock()) {
        self.udid = udid
        self.lock = lock
    }
    
    // MARK: - Public
    func image(of window: Int, as format: ImageFormat) async throws -> Data {
        try await tool.picture(of: window, as: format)
    }
    
    func film(_ window: Int, fitting fit: @Sendable (VideoSize) throws -> VideoSize) async throws -> any WindowFilm {
        // macOS answers ScreenCaptureKit in one process of a program at a time. The one that
        // asked before is cut off, and stays connected until it exits.
        guard try lock.holdUntilExit(udid, holding: .video) else { throw DigitError.filmedElsewhere }
        
        let filter = try await filter(of: window)
        let own = size(of: filter)
        let size = try fit(VideoSize(width: own.width, height: own.height))
        let configuration = configuration(at: (size.width, size.height))
        
        configuration.pixelFormat = kCVPixelFormatType_32BGRA
        configuration.minimumFrameInterval = CMTime(value: 1, timescale: 60)
        // macOS draws into no frame that is still held, and some are held at any time.
        configuration.queueDepth = 6
        
        return MacWindowFilm(size: size, filter: filter, configuration: configuration)
    }
    
    // MARK: - Private
    private func filter(of window: Int) async throws -> SCContentFilter {
        let content = try await Self.limit.wait {
            try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: false)
        }
        
        guard let found = content.windows.first(where: { candidate in Int(candidate.windowID) == window }) else {
            throw DigitError.noSuchWindow(window)
        }
        
        return SCContentFilter(desktopIndependentWindow: found)
    }
    
    private func size(of filter: SCContentFilter) -> (width: Int, height: Int) {
        (
            Int(filter.contentRect.width * CGFloat(filter.pointPixelScale)),
            Int(filter.contentRect.height * CGFloat(filter.pointPixelScale))
        )
    }
    
    private func configuration(at size: (width: Int, height: Int)) -> SCStreamConfiguration {
        let configuration = SCStreamConfiguration()
        
        configuration.width = size.width
        configuration.height = size.height
        configuration.showsCursor = false
        configuration.ignoreShadowsSingleWindow = true
        // A sheet is one.
        configuration.includeChildWindows = true
        
        return configuration
    }
}
