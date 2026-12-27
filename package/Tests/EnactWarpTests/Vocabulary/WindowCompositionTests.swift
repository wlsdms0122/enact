//
//  WindowCompositionTests.swift
//  EnactWarpTests
//
//  Created by JSilver on 12/25/26.
//

@testable import Digit
@testable import EnactWarp
import Foundation
import Testing
import Warp

@Suite("Waiting and scrolling in a window of a Mac", .serialized)
struct WindowCompositionTests {
    // MARK: - Property
    private static let whereSave = "{ closure: { parameters: [ one: Enact.Snapshot ], result: { of: { ref: one.label }, is: Save } } }"
    
    // MARK: - Initializer
    // MARK: - Test
    @Test("wait_for_in returns an element of its window once it has stopped moving")
    func waitsOutAMove() async throws {
        // Given
        let sut = MacDeviceStage(elements: [save(y: 60)], after: [[], [save(y: 10)], [save(y: 20)], [save(y: 30)]])
        
        // When
        let result = try await sut.run(
            verbCall("wait_for_in", "{ window: \(windowLiteral), where: \(Self.whereSave), debounce: 0.3 }", returns: "Enact.Snapshot")
        )
        
        // Then
        #expect(try Snapshot(result).frame.y == 60)
        #expect(try Snapshot(result).window?.number == 7)
        #expect(sut.backend.read.allSatisfy { window in window == 7 })
    }
    
    @Test("what a window says of its elements is there to choose one by, and one it says nothing of is not chosen", arguments: [
        ("result: { of: { ref: one.selected }, is: true }", "chosen"),
        ("result: { of: { ref: one.selected }, is: false }", "plain"),
        ("result: { of: { ref: one.expanded }, is: false }", "closed"),
        ("result: { of: { ref: one.placeholder }, is: Name }", "field"),
        ("result: { of: { ref: one.help }, is: Saves it }", "button"),
        ("result: { of: { ref: one.mark }, is: \"✓\" }", "item"),
        ("body: [ { let: role, type: Enact.Role, value: { case: scrollBar } } ], result: { of: { ref: one.role }, is: { ref: role } }", "bar")
    ])
    func choosesByState(_ condition: String, _ expected: String) async throws {
        // Given
        let frame = Element.Frame(x: 0, y: 0, width: 40, height: 40)
        let sut = MacDeviceStage(elements: [
            Element(label: "silent", role: .text, frame: frame),
            Element(label: "chosen", role: .container, frame: frame, selected: true),
            Element(label: "plain", role: .container, frame: frame, selected: false),
            Element(label: "closed", role: .toggle, frame: frame, expanded: false),
            Element(label: "field", role: .field, frame: frame, placeholder: "Name"),
            Element(label: "button", role: .button, frame: frame, help: "Saves it"),
            Element(label: "item", role: .button, frame: frame, mark: "✓"),
            Element(label: "bar", role: .scrollBar, frame: frame)
        ])
        let condition = "{ closure: { parameters: [ one: Enact.Snapshot ], \(condition) } }"
        
        // When
        let result = try await sut.run(
            verbCall("wait_for_in", "{ window: \(windowLiteral), where: \(condition), debounce: 0.1 }", returns: "Enact.Snapshot")
        )
        
        // Then
        #expect(try Snapshot(result).label == expected)
    }
    
    @Test("wait_for_in that never sees what it waits for is timed_out")
    func waitingEnds() async throws {
        // Given
        let sut = MacDeviceStage()
        
        // When
        let refusal = await #expect(throws: StepFailure.self) {
            _ = try await sut.run(
                verbCall("wait_for_in", "{ window: \(windowLiteral), where: \(Self.whereSave), timeout: 0.3, debounce: 0.1 }", returns: "Enact.Snapshot")
            )
        }
        
        // Then
        #expect(try #require(refusal).kind == .timedOut)
    }
    
    @Test("scroll_to_in that sees what it scrolls to whole returns it without scrolling")
    func returnsWhatIsShown() async throws {
        // Given
        let sut = MacDeviceStage(elements: [list([save(y: 300)])])
        
        // When
        let result = try await sut.run(verbCall("scroll_to_in", arguments("up", timeout: 30), returns: "Enact.Snapshot"))
        
        // Then
        #expect(try Snapshot(result).label == "Save")
        #expect(sut.backend.performed.isEmpty)
    }
    
    /// The part shown is 400 by 600 from 0,100, and a stroke crosses three fifths of it.
    @Test("scroll_to_in scrolls so the content moves in its direction while it holds nothing it scrolls to", arguments: [
        ("up", 0, 360),
        ("down", 0, -360),
        ("left", 240, 0),
        ("right", -240, 0)
    ])
    func scrollsInItsDirection(_ direction: String, _ x: Int, _ y: Int) async throws {
        // Given
        // When
        // Then
        #expect(try await scrolled(list([save(y: 0, height: 0)]), direction: direction) == "dx: \(x), dy: \(y)")
    }
    
    @Test("scroll_to_in scrolls what it holds toward the middle, along each way it is not shown whole, as far as a stroke reaches", arguments: [
        (Element.Frame(x: 10, y: 600, width: 80, height: 300), 0, 350),
        (Element.Frame(x: 10, y: 50, width: 80, height: 300), 0, -200),
        (Element.Frame(x: 10, y: 2000, width: 80, height: 40), 0, 360),
        (Element.Frame(x: 10, y: -2000, width: 80, height: 40), 0, -360),
        (Element.Frame(x: 380, y: 300, width: 80, height: 40), 220, 0),
        (Element.Frame(x: 380, y: 690, width: 81, height: 41), 221, 311),
        (Element.Frame(x: -41, y: 300, width: 81, height: 40), -201, 0)
    ])
    func scrollsTowardTheMiddle(_ frame: Element.Frame, _ x: Int, _ y: Int) async throws {
        // Given
        // When
        // Then
        #expect(try await scrolled(list([Element(label: "Save", role: .button, frame: frame)]), direction: "down") == "dx: \(x), dy: \(y)")
    }
    
    @Test("scroll_to_in takes the part of the list the window shows, not the whole of it")
    func scrollsThePartShown() async throws {
        // Given
        // When
        // Then
        #expect(try await scrolled(list([]), direction: "up", frame: (0, 500, 400, 600)) == "dx: 0, dy: 180")
    }
    
    @Test("a round of scroll_to_in with nowhere to scroll turns no wheel", arguments: [
        Element.Frame(x: 10, y: 50, width: 80, height: 700),
        Element.Frame(x: 10, y: 50, width: 80, height: 600)
    ])
    func turnsNoWheelByNothing(_ frame: Element.Frame) async throws {
        // Given
        // When
        // Then
        #expect(try await scrolled(list([Element(label: "Save", role: .button, frame: frame)]), direction: "up") == nil)
    }
    
    @Test("scroll_to_in in what was read in no window, or what its window shows nothing of, is reference_unfit and scrolls nothing", arguments: [
        snapshotLiteral(role: "container", frame: (0, 100, 400, 600), indexPath: [0]),
        snapshotLiteral(role: "container", frame: (0, 900, 400, 600), indexPath: [0], window: windowLiteral),
        snapshotLiteral(role: "container", frame: (0, 100, 0, 600), indexPath: [0], window: windowLiteral)
    ])
    func refusesWhatHasNothingToScroll(_ on: String) async throws {
        // Given
        let sut = MacDeviceStage(elements: [list([save(y: 2000)])])
        
        // When
        let refusal = await #expect(throws: StepFailure.self) {
            _ = try await sut.run(
                verbCall("scroll_to_in", "{ where: \(Self.whereSave), on: \(on), direction: { case: up }, timeout: 2 }", returns: "Enact.Snapshot")
            )
        }
        
        // Then
        #expect(try #require(refusal).kind == .referenceUnfit)
        #expect(sut.backend.performed.isEmpty)
    }
    
    // MARK: - Public
    // MARK: - Private
    private func save(y: Double, height: Double = 40) -> Element {
        Element(label: "Save", role: .button, frame: Element.Frame(x: 10, y: y, width: 80, height: height))
    }
    
    private func list(_ children: [Element]) -> Element {
        Element(label: "List", role: .container, frame: Element.Frame(x: 0, y: 100, width: 400, height: 600), children: children)
    }
    
    private func arguments(
        _ direction: String,
        frame: (Double, Double, Double, Double) = (0, 100, 400, 600),
        timeout: Double = 0.3
    ) -> String {
        let on = snapshotLiteral(role: "container", frame: frame, indexPath: [0], window: windowLiteral)
        
        return "{ where: \(Self.whereSave), on: \(on), direction: { case: \(direction) }, timeout: \(timeout), debounce: 0.1 }"
    }
    
    /// How far the first round scrolled over a list, nil where the rounds ran out with no scroll.
    private func scrolled(
        _ list: Element,
        direction: String,
        frame: (Double, Double, Double, Double) = (0, 100, 400, 600)
    ) async throws -> String? {
        let stage = MacDeviceStage(elements: [list])
        let refusal = await #expect(throws: StepFailure.self) {
            _ = try await stage.run(verbCall("scroll_to_in", arguments(direction, frame: frame), returns: "Enact.Snapshot"))
        }
        
        #expect(try #require(refusal).kind == .timedOut)
        
        return try stage.backend.performed.first.map { operation in
            let scroll = try #require(operation as? ScrollOperator)
            
            #expect(scroll.window == 7)
            
            return "dx: \(scroll.dx), dy: \(scroll.dy)"
        }
    }
}
