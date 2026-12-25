//
//  MacObservation.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

struct MacObservation {
    // MARK: - Property
    var implementations: [Implementation] {
        [
            .perform(listWindows),
            .perform(describeUI),
            .perform(describeScreen),
            .perform(screenshot)
        ]
    }
    
    private let finder: WindowFinder
    private let capture: any WindowCapture
    
    // MARK: - Initializer
    init(finder: WindowFinder, capture: any WindowCapture) {
        self.finder = finder
        self.capture = capture
    }
    
    // MARK: - Public
    // MARK: - Private
    private func listWindows(_ operation: ListWindowsOperator) async throws -> [Window] {
        try finder.windows(of: operation.bundleID)
    }
    
    private func describeUI(_ operation: DescribeUIOperator) async throws -> [Element] {
        let window = try finder.window(named: operation)
        
        guard let point = operation.point else {
            return try window.elements().map { element in Element(element, in: window.frame) }
        }
        
        let place = try window.place(of: point)
        
        return HitTest(try window.elements()).elements(at: place)
            .suffix(1)
            .map { element in Element(element, in: window.frame) }
    }
    
    private func describeScreen(_ operation: DescribeScreenOperator) async throws -> Screen {
        try finder.window(named: operation).screen()
    }
    
    private func screenshot(_ operation: ScreenshotOperator) async throws -> Data {
        try await capture.image(of: finder.window(named: operation).number, as: operation.format)
    }
}
