//
//  RecordVideoOperator.swift
//  Digit
//
//  Created by JSilver on 8/16/26.
//

import Foundation

struct RecordVideoOperator: Operator {
    typealias Result = Recording
    
    // MARK: - Property
    static let operation = Operation.recordVideo
    
    let path: String
    
    // MARK: - Initializer
    init(path: String) throws {
        self.path = try RecordingFile(path).path
    }
    
    // MARK: - Public
    // MARK: - Private
}
