//
//  SimulatorCatalog.swift
//  Digit
//
//  Created by JSilver on 12/28/26.
//

import Foundation

/// The device types and the runtimes there are to make a simulator of, as simctl lists them.
struct SimulatorCatalog: Decodable {
    private struct Entry: Decodable {
        // MARK: - Property
        let name: String
        
        // MARK: - Initializer
        // MARK: - Public
        // MARK: - Private
    }
    
    private enum CodingKeys: String, CodingKey {
        case deviceTypes = "devicetypes"
        case runtimes
    }
    
    // MARK: - Property
    private let deviceTypes: [Entry]
    private let runtimes: [Entry]
    
    // MARK: - Initializer
    init(decoding listed: String) throws {
        self = try JSONDecoder().decode(Self.self, from: Data(listed.utf8))
    }
    
    // MARK: - Public
    /// What simctl did not know, with the ones there are. Which name it knows is its to say,
    /// since it knows one by more spellings than it lists.
    func refusal(of deviceType: String, on runtime: String?, asToldBy complaint: String) -> DigitError? {
        if complaint.hasPrefix("Invalid device type") {
            return .noSuchOption(field: "device type", value: deviceType, available: names(of: deviceTypes))
        }
        
        if let runtime, complaint.hasPrefix("Invalid runtime") {
            return .noSuchOption(field: "runtime", value: runtime, available: names(of: runtimes))
        }
        
        return nil
    }
    
    // MARK: - Private
    private func names(of entries: [Entry]) -> [String] {
        Set(entries.map(\.name)).sorted()
    }
}
