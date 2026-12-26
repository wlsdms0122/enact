//
//  Value+Snapshot.swift
//  EnactWarp
//
//  Created by JSilver on 10/31/26.
//

import Foundation
import Warp

extension Warp.Value {
    package init(_ snapshot: Snapshot) throws {
        let fields: [(name: Warp.Name, value: Warp.Value)] = [
            (name: "id", value: .text(snapshot.id)),
            (name: "label", value: .text(snapshot.label)),
            (name: "value", value: .text(snapshot.value)),
            (name: "role", value: try EnactVocabulary.role.value(of: snapshot.role)),
            (name: "enabled", value: .bool(snapshot.enabled)),
            (name: "selected", value: .flag(snapshot.selected)),
            (name: "expanded", value: .flag(snapshot.expanded)),
            (name: "placeholder", value: .text(snapshot.placeholder)),
            (name: "help", value: .text(snapshot.help)),
            (name: "mark", value: .text(snapshot.mark)),
            (name: "actions", value: .array(snapshot.actions.map(Warp.Value.string))),
            (name: "frame", value: try Warp.Value(snapshot.frame)),
            (name: "track", value: try snapshot.track.map(Warp.Value.init) ?? .null),
            (name: "index_path", value: .array(snapshot.indexPath.map(Warp.Value.int))),
            (name: "window", value: try snapshot.window?.value ?? .null)
        ]
        
        self = try .holding(fields, named: EnactVocabulary.snapshotType)
    }
}
