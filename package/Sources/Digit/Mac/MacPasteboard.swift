//
//  MacPasteboard.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import AppKit
import Foundation

struct MacPasteboard {
    // MARK: - Property
    var implementations: [Implementation] {
        [
            .perform(setPasteboard),
            .perform(readPasteboard)
        ]
    }
    
    private let pasteboard: NSPasteboard
    
    // MARK: - Initializer
    init(_ pasteboard: NSPasteboard = .general) {
        self.pasteboard = pasteboard
    }
    
    // MARK: - Public
    // MARK: - Private
    private func setPasteboard(_ operation: SetPasteboardOperator) async throws {
        pasteboard.clearContents()
        pasteboard.setString(operation.text, forType: .string)
        
        guard pasteboard.string(forType: .string) == operation.text else {
            throw DigitError.commandFailed(
                command: Operation.setPasteboard.rawValue,
                message: "the pasteboard does not hold what was written"
            )
        }
    }
    
    private func readPasteboard(_: ReadPasteboardOperator) async throws -> String {
        pasteboard.string(forType: .string) ?? ""
    }
}
