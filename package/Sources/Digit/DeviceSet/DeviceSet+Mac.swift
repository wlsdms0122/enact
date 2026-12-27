//
//  DeviceSet+Mac.swift
//  Digit
//
//  Created by JSilver on 12/27/26.
//

import Foundation

extension DeviceSet {
    /// Names the Mac this runs on.
    public static let macAlias = MacProvider.alias
    
    /// Whether an argument names the Mac this runs on, which needs no simulator to be known.
    public func isMac(_ udid: String) -> Bool {
        providers.contains { provider in provider is MacProvider && provider.recognizes(udid) }
    }
}
