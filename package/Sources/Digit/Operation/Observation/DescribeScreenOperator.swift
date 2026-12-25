//
//  DescribeScreenOperator.swift
//  Digit
//
//  Created by JSilver on 8/16/26.
//

import Foundation

public struct DescribeScreenOperator: WindowedOperator {
    public typealias Result = Screen
    
    // MARK: - Property
    public static let operation = Operation.describeScreen
    
    public let window: Int?
    
    // MARK: - Initializer
    public init(window: Int? = nil) { self.window = window }
    
    // MARK: - Public
    // MARK: - Private
}
