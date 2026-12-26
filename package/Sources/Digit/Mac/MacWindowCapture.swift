//
//  MacWindowCapture.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation
import ImageIO
import ScreenCaptureKit
import UniformTypeIdentifiers

struct MacWindowCapture: WindowCapture {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Public
    func image(of window: Int, as format: ImageFormat) async throws -> Data {
        let filter = try await filter(of: window)
        let image = try await SCScreenshotManager.captureImage(
            contentFilter: filter,
            configuration: configuration(at: size(of: filter))
        )
        
        return try encoded(image, as: format)
    }
    
    func film(_ window: Int, fitting fit: @Sendable (VideoSize) throws -> VideoSize) async throws -> any WindowFilm {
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
        let content = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: false)
        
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
    
    private func encoded(_ image: CGImage, as format: ImageFormat) throws -> Data {
        let type: UTType =
            switch format {
            case .png: .png
            case .jpeg: .jpeg
            }
        let data = NSMutableData()
        
        guard let destination = CGImageDestinationCreateWithData(data, type.identifier as CFString, 1, nil) else {
            throw DigitError.unreadableOutput(of: "the picture of the window", reason: "no \(format.rawValue) is made of it")
        }
        
        CGImageDestinationAddImage(destination, image, nil)
        
        guard CGImageDestinationFinalize(destination) else {
            throw DigitError.unreadableOutput(of: "the picture of the window", reason: "no \(format.rawValue) is made of it")
        }
        
        return data as Data
    }
}
