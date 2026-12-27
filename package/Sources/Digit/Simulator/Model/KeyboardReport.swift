//
//  KeyboardReport.swift
//  Digit
//
//  Created by JSilver on 12/23/26.
//

import Foundation

/// The input report of a keyboard: the keys that are down, as a bit for each usage of
/// the keyboard page.
struct KeyboardReport: Equatable {
    // MARK: - Property
    private static let id: UInt8 = 1
    private static let keyBytes = 37
    
    let keys: Set<UInt32>
    
    var data: Data {
        var bytes = [UInt8](repeating: 0, count: Self.keyBytes)
        
        for key in keys where key / 8 < Self.keyBytes { bytes[Int(key / 8)] |= 1 << (key % 8) }
        
        return Data([Self.id] + bytes)
    }
    
    // MARK: - Initializer
    // MARK: - Public
    // MARK: - Private
}
