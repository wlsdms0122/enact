//
//  RaisingCall.swift
//  Digit
//
//  Created by JSilver on 12/26/26.
//

import FBControlCoreObjC
import Foundation

/// Makes a call of a framework that raises an Objective-C exception where it is made out of
/// turn, and throws in its place. One that is not caught ends the process.
struct RaisingCall: Sendable {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Public
    /// What the frames between the raise and here hold is leaked, so `call` does nothing else.
    func run<Answer>(_ call: () -> Answer) throws -> Answer {
        var answer: Answer?
        
        do {
            try FBObjCExceptionGuard.run { answer = call() }
        } catch {
            throw DigitError.recordingFailed(reason: "macOS refused a call: \(error.localizedDescription)")
        }
        
        guard let answer else { throw DigitError.recordingFailed(reason: "macOS refused a call") }
        
        return answer
    }
    
    // MARK: - Private
}
