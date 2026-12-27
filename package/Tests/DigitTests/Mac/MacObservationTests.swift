//
//  MacObservationTests.swift
//  DigitTests
//
//  Created by JSilver on 12/25/26.
//

@testable import Digit
import Foundation
import Testing

@Suite("A window of a Mac is listed, read and pictured by its number")
struct MacObservationTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("the shown windows come from the front to the back, and the others by number")
    func listsInOrder() async throws {
        // Given
        let stage = MacStage()
        stage.processes = ["com.one": [RunningProcess(identifier: 1, launched: nil)]]
        stage.add(window: 30, of: 1, title: "front", isKey: true)
        stage.add(window: 10, of: 2, title: "")
        stage.add(window: 25, of: 1, isShown: false, isMinimized: true)
        stage.add(window: 5, of: 2, isShown: false)
        // One of a process that does not answer.
        stage.server.append(ServerWindow(number: 1, process: 3, frame: .nowhere, isShown: true))
        let sut = stage.device()
        
        // When
        let windows = try await sut.run(ListWindowsOperator())
        let own = try await sut.run(ListWindowsOperator(bundleID: "com.one"))
        let none = try await sut.run(ListWindowsOperator(bundleID: "com.none"))
        
        // Then
        #expect(windows.map(\.number) == [30, 10, 5, 25])
        #expect(windows.map(\.bundleID) == ["com.one", nil, nil, "com.one"])
        #expect(windows.map(\.title) == ["front", nil, nil, nil])
        #expect(windows.map(\.isMinimized) == [false, false, false, true])
        #expect(windows.map(\.isShown) == [true, true, false, false])
        // Its application is behind, so the person's keys do not go to it.
        #expect(windows.map(\.isKeyWindow) == [true, false, false, false])
        #expect(own.map(\.number) == [30, 25])
        #expect(none.isEmpty)
    }
    
    @Test("the windows are not told as none where macOS does not say which application is in front")
    func refusesWithoutTheFront() async {
        // Given
        let stage = MacStage()
        stage.add(window: 7, of: 1)
        stage.front = nil
        let sut = stage.device()
        
        // When
        let refusal = await #expect(throws: DigitError.self) { try await sut.run(ListWindowsOperator()) }
        
        // Then
        #expect(refusal?.refusesArgument == false)
    }
    
    @Test("a window in JSON has the fields of the specification, without a bundle id or a title that is none")
    func encodesAWindow() throws {
        // Given
        let frame = Element.Frame(x: 1, y: 2, width: 3, height: 4)
        let encoder = JSONEncoder()
        encoder.outputFormatting = .sortedKeys
        
        // When
        let named = try encoder.encode(
            Window(
                number: 7,
                bundleID: "com.one",
                title: "One",
                frame: frame,
                isMinimized: true,
                isShown: false,
                isKeyWindow: true
            )
        )
        let bare = try encoder.encode(
            Window(
                number: 7,
                bundleID: nil,
                title: nil,
                frame: frame,
                isMinimized: false,
                isShown: true,
                isKeyWindow: false
            )
        )
        
        // Then
        #expect(
            String(decoding: named, as: UTF8.self)
                == #"{"bundleID":"com.one","frame":{"height":4,"width":3,"x":1,"y":2},"keyWindow":true,"minimized":true,"shown":false,"title":"One","window":7}"#
        )
        #expect(
            String(decoding: bare, as: UTF8.self)
                == #"{"frame":{"height":4,"width":3,"x":1,"y":2},"keyWindow":false,"minimized":false,"shown":true,"window":7}"#
        )
    }
    
    @Test("a window whose number macOS does not tell is known by where it stands, unless another stands there")
    func matchesByFrame() async throws {
        // Given
        let elsewhere = Element.Frame(x: 0, y: 0, width: 200, height: 100)
        let stage = MacStage()
        stage.processes = [
            "com.apart": [RunningProcess(identifier: 1, launched: nil)],
            "com.stacked": [RunningProcess(identifier: 2, launched: nil)]
        ]
        stage.add(window: 1, of: 1, title: "one", isNumbered: false)
        stage.add(window: 2, of: 1, title: "two", frame: elsewhere, isNumbered: false)
        stage.add(window: 3, of: 2, isNumbered: false)
        stage.add(window: 4, of: 2, isNumbered: false)
        let sut = stage.device()
        
        // When
        let apart = try await sut.run(ListWindowsOperator(bundleID: "com.apart"))
        let refusal = await #expect(throws: DigitError.self) {
            _ = try await sut.run(ListWindowsOperator(bundleID: "com.stacked"))
        }
        
        // Then
        #expect(apart.map(\.title) == ["one", "two"])
        #expect(refusal?.refusesArgument == false)
    }
    
    @Test("a window opened while the windows are read takes no number of one that stands in its place")
    func leavesOutAWindowJustOpened() async throws {
        // Given
        let stage = MacStage()
        stage.add(window: 9, of: 1, title: "opened", elements: [stage.node("AXButton", identifier: "opened")])
        stage.add(window: 7, of: 1, title: "there", elements: [stage.node("AXButton", identifier: "there")])
        stage.server.removeAll { window in window.number == 9 }
        let sut = stage.device()
        
        // When
        let windows = try await sut.run(ListWindowsOperator())
        let elements = try await sut.run(DescribeUIOperator(window: 7))
        
        // Then
        #expect(windows.map(\.number) == [7])
        #expect(windows.map(\.title) == ["there"])
        #expect(elements.map(\.id) == ["there"])
    }
    
    @Test("an element is placed from the corner of its window and told in Digit's words")
    func describesAWindow() async throws {
        // Given
        let stage = MacStage()
        let field = stage.node(
            "AXTextField",
            subrole: "AXSecureTextField",
            identifier: "secret",
            title: "Title",
            description: "",
            value: "1",
            frame: Element.Frame(x: 110, y: 70, width: 50, height: 20),
            isEnabled: false,
            actions: ["AXRaise", "Name:Clear it\nTarget:0x0\nSelector:(null)", "AXPress"]
        )
        stage.add(window: 7, of: 1, elements: [stage.node("AXGroup", description: "Form", children: [field])])
        
        // When
        let elements = try await stage.device().run(DescribeUIOperator(window: 7))
        
        // Then
        let group = try #require(elements.first)
        let element = try #require(group.children.first)
        
        #expect(group.role == .container)
        #expect(group.label == "Form")
        #expect(group.frame == .nowhere)
        #expect(element.id == "secret")
        #expect(element.label == "Title")
        #expect(element.value == "1")
        #expect(element.role == .secureField)
        #expect(element.frame == Element.Frame(x: 10, y: 20, width: 50, height: 20))
        #expect(!element.enabled)
        #expect(element.actions == ["press", "Clear it"])
    }
    
    @Test("an element says what macOS says of its state, and nothing where macOS says none or an empty text")
    func tellsStates() async throws {
        // Given
        let stage = MacStage()
        stage.add(window: 7, of: 1, elements: [
            stage.node("AXRow", isSelected: false, isExpanded: true),
            stage.node("AXTextField", placeholder: "Search", help: "Finds a note"),
            stage.node("AXMenuItem", placeholder: "", help: "", mark: "✓"),
            stage.node("AXMenuItem", mark: "")
        ])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .sortedKeys
        
        // When
        let elements = try await stage.device().run(DescribeUIOperator(window: 7))
        
        // Then
        #expect(elements.map(\.selected) == [false, nil, nil, nil])
        #expect(elements.map(\.expanded) == [true, nil, nil, nil])
        #expect(elements.map(\.placeholder) == [nil, "Search", nil, nil])
        #expect(elements.map(\.help) == [nil, "Finds a note", nil, nil])
        #expect(elements.map(\.mark) == [nil, nil, "✓", nil])
        #expect(
            String(decoding: try encoder.encode(try #require(elements.last)), as: UTF8.self)
                == #"{"actions":[],"children":[],"enabled":true,"frame":{"height":0,"width":0,"x":0,"y":0},"role":"button"}"#
        )
    }
    
    @Test("the element that answers at a point is the last in reading order that holds it", arguments: [
        (Point(x: 15, y: 15), "inner"),
        (Point(x: 5, y: 5), "outer"),
        (Point(x: 45, y: 45), "over"),
        (Point(x: 50, y: 5), nil),
        (Point(x: 5, y: 50), nil)
    ] as [(Point, String?)])
    func answersAtAPoint(_ point: Point, _ expected: String?) async throws {
        // Given
        let stage = MacStage()
        let frame = { (x: Double, side: Double) in Element.Frame(x: 100 + x, y: 50 + x, width: side, height: side) }
        // It stands out of the element it is inside, so it holds nothing out there.
        let inner = stage.node("AXButton", identifier: "inner", frame: frame(10, 100))
        stage.add(
            window: 7,
            of: 1,
            elements: [
                stage.node("AXGroup", identifier: "outer", frame: frame(0, 50), children: [inner]),
                stage.node("AXButton", identifier: "over", frame: frame(40, 20))
            ]
        )
        
        // When
        let elements = try await stage.device().run(DescribeUIOperator(window: 7, at: point))
        
        // Then
        #expect(elements.map(\.id) == (expected.map { id in [id] } ?? []))
    }
    
    @Test("what macOS draws over a window answers wherever it is, and what is under it does not", arguments: [
        "AXMenu", "AXPopover", "AXSheet", "AXDrawer"
    ], [
        (Point(x: 60, y: 310), "last"),
        (Point(x: 120, y: 40), "first"),
        (Point(x: 55, y: 35), "first"),
        (Point(x: 120, y: 100), "over"),
        (Point(x: 190, y: 40), "under"),
        (Point(x: 5, y: 5), "opener"),
        (Point(x: 410, y: 5), nil),
        (Point(x: -5, y: 5), nil)
    ] as [(Point, String?)])
    func answersOverAWindow(_ role: String, _ expected: (point: Point, id: String?)) async throws {
        // Given
        let stage = MacStage()
        let node = { (role: String, id: String, x: Double, y: Double, height: Double, children: [AccessibilityNode]) in
            stage.node(
                role,
                identifier: id,
                frame: Element.Frame(x: 100 + x, y: 50 + y, width: 100, height: height),
                children: children
            )
        }
        let over = node(role, "over", 50, 30, 300, [
            node("AXMenuItem", "first", 50, 30, 20, []),
            node("AXMenuItem", "last", 50, 300, 20, [])
        ])
        stage.add(window: 7, of: 1, elements: [
            node("AXGroup", "opener", 0, 0, 40, [over]),
            node("AXButton", "under", 110, 30, 20, []),
            node("AXButton", "edge", 350, 0, 20, [])
        ])
        
        // When
        let elements = try await stage.device().run(DescribeUIOperator(window: 7, at: expected.point))
        
        // Then
        #expect(elements.map(\.id) == (expected.id.map { id in [id] } ?? []))
    }
    
    @Test("an item of a menu that has no frame of its own answers where the item is")
    func answersInAMenuWithoutAFrame() async throws {
        // Given
        let stage = MacStage()
        let item = stage.node("AXMenuItem", identifier: "item", frame: Element.Frame(x: 120, y: 200, width: 80, height: 20))
        let menu = stage.node("AXMenu", frame: Element.Frame(x: -900, y: 300, width: 0, height: 0), children: [item])
        let opener = Element.Frame(x: 100, y: 50, width: 100, height: 40)
        stage.add(window: 7, of: 1, elements: [stage.node("AXGroup", frame: opener, children: [menu])])
        
        // When
        let elements = try await stage.device().run(DescribeUIOperator(window: 7, at: Point(x: 30, y: 155)))
        
        // Then
        #expect(elements.map(\.id) == ["item"])
    }
    
    @Test("a window has the size of its frame, and nothing of it answers at that size")
    func measuresAWindow() async throws {
        // Given
        let stage = MacStage()
        let frame = Element.Frame(x: 100, y: 50, width: 500, height: 300)
        stage.add(window: 7, of: 1, isShown: false, isMinimized: true, elements: [stage.node("AXGroup", frame: frame)])
        let sut = stage.device()
        
        // When
        let screen = try await sut.run(DescribeScreenOperator(window: 7))
        let last = try await sut.run(DescribeUIOperator(window: 7, at: Point(x: 399, y: 0)))
        let past = try await sut.run(DescribeUIOperator(window: 7, at: Point(x: 400, y: 0)))
        
        // Then
        #expect(screen == (try Screen(width: 400, height: 300)))
        #expect(last.count == 1 && past.isEmpty)
        #expect(try await sut.run(ScreenshotOperator(window: 7, format: .jpeg)) == Data("7 jpeg".utf8))
    }
    
    @Test("no window is listed, read or pictured while the Mac is locked")
    func refusesWhileLocked() async {
        // Given
        let stage = MacStage()
        stage.add(window: 7, of: 1)
        stage.isLocked = true
        let sut = stage.device()
        
        // When
        let refusals = [
            await #expect(throws: DigitError.self) { _ = try await sut.run(ListWindowsOperator()) },
            await #expect(throws: DigitError.self) { _ = try await sut.run(DescribeUIOperator(window: 7)) },
            await #expect(throws: DigitError.self) { _ = try await sut.run(DescribeScreenOperator(window: 7)) },
            await #expect(throws: DigitError.self) { _ = try await sut.run(ScreenshotOperator(window: 7)) }
        ]
        
        // Then
        #expect(refusals.allSatisfy { refusal in if case .locked? = refusal { true } else { false } })
    }
    
    @Test("a number that is no window's is the device's refusal")
    func refusesAnUnknownWindow() async {
        // Given
        let sut = MacStage().device()
        
        // When
        let refusal = await #expect(throws: DigitError.self) { _ = try await sut.run(DescribeUIOperator(window: 7)) }
        
        // Then
        #expect(refusal?.refusesArgument == false)
    }
    
    @Test(
        "a number accessibility gives no window for is told as one that may be on another Space, unless it is shown",
        arguments: [false, true]
    )
    func refusesAWindowOutOfReach(isShown: Bool) async {
        // Given
        let stage = MacStage()
        stage.add(window: 7, of: 1)
        stage.server.append(ServerWindow(number: 8, process: 1, frame: .nowhere, isShown: isShown))
        let sut = stage.device()
        
        // When
        let refusals = [
            await #expect(throws: DigitError.self) { _ = try await sut.run(DescribeUIOperator(window: 8)) },
            await #expect(throws: DigitError.self) { _ = try await sut.run(ScreenshotOperator(window: 8)) },
            await #expect(throws: DigitError.self) { try await sut.run(InsertTextOperator(window: 8, "a")) }
        ]
        
        // Then
        #expect(refusals.allSatisfy { refusal in refusal?.refusesArgument == false })
        #expect(refusals.allSatisfy { refusal in refusal?.description.contains("another Space") == !isShown })
        #expect(stage.sent.isEmpty)
    }
    
    // MARK: - Public
    // MARK: - Private
}
