//
//  Report+Rendering.swift
//  Enact
//
//  Created by JSilver on 8/16/26.
//

import Foundation

extension Report {
    public var plain: String {
        var lines = [[scenario, device, outcome.rawValue, "\(durationMs)ms"]
            .joined(separator: "  ")]
        
        if let refused {
            lines.append("  refused: \(refused.rawValue): \(detail ?? "")")
        } else if let detail {
            lines.append("  \(detail)")
        }
        
        if let stop {
            lines.append(
                "  \(stop.before ? "stop-before" : "stop-at"): \(stop.at), \(stop.reached ? "reached" : "never reached")"
            )
        }
        
        lines += steps.flatMap { $0.lines(indent: 1) }
        
        if !failures.isEmpty {
            lines.append("")
            lines.append("  failures: " + failures.joined(separator: ", "))
        }
        
        if let result, result.value != .null {
            lines.append("")
            lines.append("  returned  \(result.summary)")
        }
        
        if !recordings.isEmpty {
            lines.append("")
            lines += recordings.map { "  recorded  \($0)" }
        }
        
        if !lostRecordings.isEmpty {
            lines.append("")
            lines += lostRecordings.map { lost in "  lost      \(lost.path): \(lost.reason)" }
        }
        
        if let reportPath {
            lines.append("")
            lines.append("  report    \(reportPath)")
        } else if let lostReport {
            lines.append("")
            lines.append("  lost      the report: \(lostReport)")
        }
        
        return lines.joined(separator: "\n")
    }
    
    public func json() throws -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        
        return String(decoding: try encoder.encode(self), as: UTF8.self)
    }
}
