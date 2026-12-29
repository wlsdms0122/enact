//
//  Snapshot+Press.swift
//  EnactWarp
//
//  Created by JSilver on 11/1/26.
//

import Digit
import Foundation

extension Snapshot {
    // MARK: - Public
    /// Where a press on this snapshot lands, at fractions of its frame or its
    /// middle, on the screen or in the window it is made in. A press is refused
    /// where it would do nothing, or touch nothing it was aimed at: on a
    /// disabled element, on one with no area, off the screen, or where the
    /// element answering at that point is neither this one nor one inside it,
    /// as when the screen moved since the look or an element reaching past it
    /// is drawn over it. An element drawn within its frame, or one that
    /// accessibility does not answer for, is not told apart.
    func pressed(at fraction: Point?, on device: Device, in window: Int? = nil) async throws -> Point {
        let point = try place(at: fraction)
        let screen = try await device.run(DescribeScreenOperator(window: window))
        
        guard screen.contains(point) else {
            throw StepFailure(
                .referenceUnfit,
                "\(named) would be pressed at \(spelled(point.x)), \(spelled(point.y)), "
                    + "off the \(window == nil ? "screen" : "window") of \(spelled(screen.width)) by \(spelled(screen.height))"
            )
        }
        
        try await expectAnswer(at: point, on: device, in: window)
        
        return point
    }
    
    /// Where this snapshot does an action of its own, its middle. It is refused as a press
    /// is, but for a point off the window, where an item of an open menu can be.
    func acting(on device: Device, in window: Int?) async throws -> Point {
        guard let window else { return try await pressed(at: nil, on: device) }
        
        let point = try place(at: nil)
        
        try await expectAnswer(at: point, on: device, in: window)
        
        return point
    }
    
    /// The snapshot as a refusal names it: by its label, its id, or its role.
    var named: String {
        if let label, !label.isEmpty { return "the snapshot '\(label)'" }
        if let id, !id.isEmpty { return "the snapshot #\(id)" }
        
        return "the \(role) snapshot"
    }
    
    // MARK: - Private
    private func place(at fraction: Point?) throws -> Point {
        guard enabled else {
            throw StepFailure(.referenceUnfit, "\(named) is not enabled, so a press on it does nothing")
        }
        
        guard !frame.isEmpty else {
            throw StepFailure(.referenceUnfit, "\(named) has no width or no height, so there is no place on it to press")
        }
        
        return frame.point(at: fraction)
    }
    
    private func expectAnswer(at point: Point, on device: Device, in window: Int?) async throws {
        let answering = try await device.run(DescribeUIOperator(window: window, at: point)).first
        
        guard let answering, frame.contains(answering.frame) else {
            let found = answering.map { element in "\(element.named) answers there" } ?? "nothing answers there"
            
            throw StepFailure(
                .referenceUnfit,
                "\(named) would be pressed at \(spelled(point.x)), \(spelled(point.y)), but \(found)"
            )
        }
    }
    
    /// A coordinate in points, whole where it is whole.
    private func spelled(_ coordinate: Double) -> String {
        Int(exactly: coordinate).map(String.init) ?? String(coordinate)
    }
}
