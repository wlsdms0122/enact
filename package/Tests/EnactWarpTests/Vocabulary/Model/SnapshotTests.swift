//
//  SnapshotTests.swift
//  EnactWarpTests
//
//  Created by JSilver on 10/31/26.
//

@testable import Digit
@testable import EnactWarp
import Foundation
import Testing
import Warp

@Suite("A snapshot is an element as one look saw it")
struct SnapshotTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("text is trimmed, and only a slider carries a rail, its innermost slider's frame")
    func aSnapshotOfAnElement() {
        // Given
        let rail = Element(role: .slider, frame: Element.Frame(x: 10, y: 20, width: 200, height: 4))
        let slider = Element(
            id: " volume ",
            label: "Volume\n",
            value: "50%",
            role: .slider,
            frame: Element.Frame(x: 0, y: 0, width: 220, height: 44),
            children: [rail]
        )
        let button = Element(
            label: "Save",
            role: .button,
            frame: Element.Frame(x: 0, y: 0, width: 80, height: 40),
            selected: false,
            placeholder: " Name ",
            help: "Saves it\n",
            mark: "-"
        )
        
        // When
        let sut = (slider: Snapshot(slider, at: [0]), button: Snapshot(button, at: [1]))
        
        // Then
        #expect(sut.slider.id == "volume")
        #expect(sut.slider.label == "Volume")
        #expect(sut.slider.track == rail.frame)
        #expect(sut.slider.selected == nil && sut.slider.expanded == nil && sut.slider.placeholder == nil)
        #expect(sut.button.track == nil)
        #expect(sut.button.selected == false)
        #expect(sut.button.placeholder == "Name")
        #expect(sut.button.help == "Saves it")
        #expect(sut.button.mark == "-")
    }
    
    @Test("a snapshot crosses into a scenario and back as it was, read from a screen or in a window", arguments: [
        nil, WindowSnapshot(RecordingMac.window)
    ])
    func aSnapshotRoundTrips(_ window: WindowSnapshot?) throws {
        // Given
        let sut = Snapshot(
            id: nil,
            label: "Save",
            value: nil,
            role: .secureField,
            enabled: false,
            selected: true,
            expanded: false,
            placeholder: "Name",
            help: nil,
            mark: "✓",
            actions: ["activate"],
            frame: Element.Frame(x: 1, y: 2, width: 3, height: 4),
            track: nil,
            indexPath: [0, 2],
            window: window
        )
        
        // When
        let crossed = try Snapshot(try Warp.Value(sut))
        
        // Then
        #expect(crossed == sut)
    }
    
    @Test("a look written down reads back as it was, and one of a screen says nothing of a window", arguments: [
        nil, WindowSnapshot(RecordingMac.window)
    ])
    func aLookIsWrittenDown(_ window: WindowSnapshot?) throws {
        // Given
        let sut = Look(
            screen: try Screen(width: 400, height: 800),
            tree: [Element(label: "Save", role: .button, frame: Element.Frame(x: 0, y: 0, width: 80, height: 40))],
            window: window
        )
        
        // When
        let written = try JSONEncoder().encode(sut)
        
        // Then
        #expect(try JSONDecoder().decode(Look.self, from: written) == sut)
        #expect(String(decoding: written, as: UTF8.self).contains("window") == (window != nil))
    }
    
    // MARK: - Public
    // MARK: - Private
}
