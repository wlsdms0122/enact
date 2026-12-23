//
//  RecordLogOperator.swift
//  Digit
//
//  Created by JSilver on 11/11/26.
//

import Foundation

struct RecordLogOperator: Operator {
    typealias Result = Recording
    
    // MARK: - Property
    static let operation = Operation.recordLog
    
    let path: String
    let predicate: String?
    
    // MARK: - Initializer
    init(path: String, predicate: String?) throws {
        self.path = try RecordingFile(path).path
        self.predicate = predicate
    }
    
    // MARK: - Public
    // MARK: - Private
}
