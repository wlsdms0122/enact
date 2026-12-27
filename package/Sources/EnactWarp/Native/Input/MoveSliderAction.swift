//
//  MoveSliderAction.swift
//  EnactWarp
//
//  Created by JSilver on 10/31/26.
//

import Digit
import Foundation
import Warp

struct MoveSliderAction: EnactAction {
    enum Parameters: Int, ParameterSet {
        case on
        case value
        
        // MARK: - Property
        var declared: Parameter {
            switch self {
            case .on:
                Parameter(name: "on")
            
            case .value:
                Parameter(name: "value")
            }
        }
        
        // MARK: - Initializer
        // MARK: - Public
        // MARK: - Private
    }
    
    // MARK: - Property
    static let operations: Set<Digit.Operation> = [.moveSlider]
    
    // MARK: - Initializer
    // MARK: - Public
    func act(_ invocation: Invocation<Self>, in environment: EnactEnvironment) async throws -> Warp.Value {
        let snapshot = try invocation.snapshot(.on)
        
        guard let track = snapshot.track else {
            throw StepFailure(.referenceUnfit, "\(snapshot.named) has no track: the look saw no slider rail there")
        }
        
        guard !track.isEmpty else {
            throw StepFailure(.referenceUnfit, "the track of \(snapshot.named) has no width or no height, so there is no way along it")
        }
        
        try await environment.device.run(
            MoveSliderOperator(
                frame: track,
                from: try position(of: snapshot),
                to: try invocation.double(.value),
                duration: 0.4
            )
        )
        
        return .null
    }
    
    // MARK: - Private
    /// Where the thumb stands, read off the value the screen gives a slider: a
    /// fraction or a percentage. Some languages write a space before the `%`.
    private func position(of snapshot: Snapshot) throws -> Double {
        let text = (snapshot.value ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let position = text.hasSuffix("%")
            ? Double(text.dropLast().trimmingCharacters(in: .whitespaces)).map { percent in percent / 100 }
            : Double(text)
        
        if let position, (0...1).contains(position) { return position }
        
        throw StepFailure(
            .referenceUnfit,
            "the snapshot's value does not say where the slider is, a fraction from 0 to 1 or a percentage to 100, but "
                + (text.isEmpty ? "nothing" : "'\(text)'")
        )
    }
}
