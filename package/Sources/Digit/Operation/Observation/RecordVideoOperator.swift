//
//  RecordVideoOperator.swift
//  Digit
//
//  Created by JSilver on 8/16/26.
//

import Foundation

struct RecordVideoOperator: WindowedOperator {
    typealias Result = Recording
    
    // MARK: - Property
    static let operation = Operation.recordVideo
    
    let window: Int?
    let path: String
    
    // MARK: - Initializer
    init(window: Int? = nil, path: String) throws {
        self.window = window
        self.path = try RecordingFile(path).path
    }
    
    // MARK: - Public
    // MARK: - Private
}
