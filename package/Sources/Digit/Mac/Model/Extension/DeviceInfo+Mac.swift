//
//  DeviceInfo+Mac.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation
import IOKit
import SystemConfiguration

extension DeviceInfo {
    /// The Mac this runs on.
    static func mac() throws -> DeviceInfo {
        let platform = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("IOPlatformExpertDevice"))
        defer { IOObjectRelease(platform) }
        
        let property = IORegistryEntryCreateCFProperty(platform, kIOPlatformUUIDKey as CFString, kCFAllocatorDefault, 0)
        
        guard let udid = property?.takeRetainedValue() as? String else {
            throw DigitError.unreadableOutput(of: "the hardware UUID of the Mac", reason: "macOS gave none")
        }
        
        let version = ProcessInfo.processInfo.operatingSystemVersion
        let patch = version.patchVersion == 0 ? "" : ".\(version.patchVersion)"
        
        return DeviceInfo(
            kind: .mac,
            udid: udid.uppercased(),
            name: SCDynamicStoreCopyComputerName(nil, nil) as String? ?? ProcessInfo.processInfo.hostName,
            osVersion: "macOS \(version.majorVersion).\(version.minorVersion)\(patch)",
            state: .booted
        )
    }
}
