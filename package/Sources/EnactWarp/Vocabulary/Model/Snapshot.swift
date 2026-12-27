//
//  Snapshot.swift
//  EnactWarp
//
//  Created by JSilver on 10/31/26.
//

import Digit
import Foundation
import Warp

/// An element as one look saw it, the `Enact.Snapshot` a scenario holds. A
/// slider carries its rail, the frame a thumb travels along. The index path is
/// where the element sits in the tree the look read: its place among its
/// parent's children, after its parent's own path. One read in a window of a Mac
/// carries the window.
package struct Snapshot: Sendable, Equatable, Codable {
    private enum CodingKeys: String, CodingKey {
        case id
        case label
        case value
        case role
        case enabled
        case selected
        case expanded
        case placeholder
        case help
        case mark
        case actions
        case frame
        case track
        case indexPath = "index_path"
        case window
    }
    
    // MARK: - Property
    package let id: String?
    package let label: String?
    package let value: String?
    package let role: Role
    package let enabled: Bool
    package let selected: Bool?
    package let expanded: Bool?
    package let placeholder: String?
    package let help: String?
    package let mark: String?
    package let actions: [String]
    package let frame: Element.Frame
    package let track: Element.Frame?
    package let indexPath: [Int]
    package let window: WindowSnapshot?
    
    // MARK: - Initializer
    package init(
        id: String?,
        label: String?,
        value: String?,
        role: Role,
        enabled: Bool,
        selected: Bool? = nil,
        expanded: Bool? = nil,
        placeholder: String? = nil,
        help: String? = nil,
        mark: String? = nil,
        actions: [String],
        frame: Element.Frame,
        track: Element.Frame?,
        indexPath: [Int],
        window: WindowSnapshot? = nil
    ) {
        self.id = id
        self.label = label
        self.value = value
        self.role = role
        self.enabled = enabled
        self.selected = selected
        self.expanded = expanded
        self.placeholder = placeholder
        self.help = help
        self.mark = mark
        self.actions = actions
        self.frame = frame
        self.track = track
        self.indexPath = indexPath
        self.window = window
    }
    
    package init(_ element: Element, at indexPath: [Int], in window: WindowSnapshot? = nil) {
        self.init(
            id: element.id.map(Self.trimmed),
            label: element.label.map(Self.trimmed),
            value: element.value.map(Self.trimmed),
            role: element.role,
            enabled: element.enabled,
            selected: element.selected,
            expanded: element.expanded,
            placeholder: element.placeholder.map(Self.trimmed),
            help: element.help.map(Self.trimmed),
            mark: element.mark.map(Self.trimmed),
            actions: element.actions,
            frame: element.frame,
            track: element.role == .slider ? Self.rail(of: element).frame : nil,
            indexPath: indexPath,
            window: window
        )
    }
    
    package init(_ value: Warp.Value) throws {
        guard case let .struct(held) = value,
            let role = held["role"].flatMap(EnactVocabulary.role.word(of:)),
            case let .bool(enabled) = held["enabled"],
            case let .array(actions) = held["actions"],
            case let .array(indexPath) = held["index_path"]
        else {
            throw RunRefused("\(value) is not an \(EnactVocabulary.snapshotType)")
        }
        
        self.init(
            id: try held["id"]?.optionalText(),
            label: try held["label"]?.optionalText(),
            value: try held["value"]?.optionalText(),
            role: role,
            enabled: enabled,
            selected: try held["selected"]?.optionalFlag(),
            expanded: try held["expanded"]?.optionalFlag(),
            placeholder: try held["placeholder"]?.optionalText(),
            help: try held["help"]?.optionalText(),
            mark: try held["mark"]?.optionalText(),
            actions: try actions.compactMap { action in try action.optionalText() },
            frame: try Element.Frame(held["frame"] ?? .null),
            track: held["track"] == .null ? nil : try Element.Frame(held["track"] ?? .null),
            indexPath: try indexPath.map { place in
                guard case let .int(index) = place else { throw RunRefused("\(place) is no place in an index path") }
                
                return index
            },
            window: held["window"] == .null ? nil : try WindowSnapshot(held["window"] ?? .null)
        )
    }
    
    // MARK: - Public
    // MARK: - Private
    private static func rail(of element: Element) -> Element {
        guard let inner = element.children.first(where: { child in child.role == .slider }) else { return element }
        
        return rail(of: inner)
    }
    
    private static func trimmed(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
