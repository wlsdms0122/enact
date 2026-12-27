//
//  OutputDirectory+Screenshot.swift
//  EnactWarp
//
//  Created by JSilver on 12/25/26.
//

import Foundation

extension OutputDirectory {
    /// Writes a PNG under a name, `shot` where there is none, and says where it is.
    func write(screenshot: Data, named name: String?) async throws -> String {
        try await write(name ?? "shot", pathExtension: "png") { destination in
            try screenshot.write(to: destination)
            
            return destination.path
        }
    }
}
