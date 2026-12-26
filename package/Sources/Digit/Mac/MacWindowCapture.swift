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
        let content = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: false)
        
        guard let found = content.windows.first(where: { candidate in Int(candidate.windowID) == window }) else {
            throw DigitError.noSuchWindow(window)
        }
        
        let filter = SCContentFilter(desktopIndependentWindow: found)
        let configuration = SCStreamConfiguration()
        
        configuration.width = Int(filter.contentRect.width * CGFloat(filter.pointPixelScale))
        configuration.height = Int(filter.contentRect.height * CGFloat(filter.pointPixelScale))
        configuration.showsCursor = false
        configuration.ignoreShadowsSingleWindow = true
        // A sheet is one.
        configuration.includeChildWindows = true
        
        let image = try await SCScreenshotManager.captureImage(contentFilter: filter, configuration: configuration)
        
        return try encoded(image, as: format)
    }
    
    // MARK: - Private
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
