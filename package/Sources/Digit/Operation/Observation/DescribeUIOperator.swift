//
//  DescribeUIOperator.swift
//  Digit
//
//  Created by JSilver on 8/16/26.
//

import Foundation

public struct DescribeUIOperator: WindowedOperator {
    public typealias Result = [Element]
    
    // MARK: - Property
    public static let operation = Operation.describeUI
    
    public let window: Int?
    public let point: Point?
    
    // MARK: - Initializer
    public init(window: Int? = nil, at point: Point? = nil) {
        self.window = window
        self.point = point
    }
    
    // MARK: - Public
    // MARK: - Private
}
