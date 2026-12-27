//
//  StepReport+Rendering.swift
//  Enact
//
//  Created by JSilver on 8/16/26.
//

import Foundation

extension StepReport {
    func lines(indent: Int) -> [String] {
        let pad = String(repeating: "  ", count: indent)
        let mark = switch status {
        case .running:
            "…"
        
        case .ok:
            "✓"
        
        case .failed:
            "✗"
        }
        
        var line = "\(pad)\(mark) \(id.padding(toLength: max(id.count, 18), withPad: " ", startingAt: 0))"
            + "  \(kind ?? "value")  \(ms)ms"
        
        if let failure { line += "  \(failure.kind.rawValue): \(failure.detail)" }
        
        var lines = [line]
        
        if let returned { lines.append("\(pad)    returned  \(returned.summary)") }
        if rescued == true { lines.append("\(pad)    rescued") }
        
        if let evidence {
            if let summary = evidence.summary { lines.append("\(pad)    screen  \(summary.line)") }
            
            for (name, path) in [("screenshot", evidence.screenshot), ("look", evidence.look)] {
                if let path { lines.append("\(pad)    \(name)  \(path)") }
            }
        }
        
        lines += (steps ?? []).flatMap { $0.lines(indent: indent + 1) }
        
        for round in rounds ?? [] {
            lines.append("\(pad)    round \(round.index)")
            lines += round.steps.flatMap { $0.lines(indent: indent + 2) }
        }
        
        return lines
    }
}
