//
//  UnkeptRecording.swift
//  Digit
//
//  Created by JSilver on 12/24/26.
//

import Foundation

/// A recording that has ended, and whose file was not kept. Nothing of it runs on, as
/// it may after any other failure to stop one.
struct UnkeptRecording: Error {
    // MARK: - Property
    let reason: DigitError
    
    // MARK: - Initializer
    // MARK: - Public
    // MARK: - Private
}
