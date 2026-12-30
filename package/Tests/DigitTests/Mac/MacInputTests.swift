//
//  MacInputTests.swift
//  DigitTests
//
//  Created by JSilver on 12/25/26.
//

@testable import Digit
import Foundation
import Testing

@Suite("Input goes to one window, which is told that it is key around it")
struct MacInputTests {
    // MARK: - Property
    private static let outside = Point(x: -10_000, y: -10_000)
    private static let point = Point(x: 10, y: 20)
    
    /// What wakes a window that is not key, before a press.
    private static let waking: [WindowEvent] = [
        .keyWindow(true),
        .button(.left, .down, at: outside, count: 1, modifiers: []),
        .button(.left, .up, at: outside, count: 1, modifiers: [])
    ]
    
    // MARK: - Initializer
    // MARK: - Test
    @Test("a double click behind wakes the window, holds the modifiers over both and lets all of it go")
    func clicksBehind() async throws {
        // Given
        let stage = MacStage()
        stage.add(window: 7, of: 1)
        
        // When
        try await stage.device().run(
            ClickOperator(window: 7, at: Self.point, button: .right, count: 2, modifiers: [.shift, .command, .shift])
        )
        
        // Then
        let both: Set<Modifier> = [.shift, .command]
        
        #expect(stage.sent == Self.waking + [
            .modifier(.shift, isDown: true, held: [.shift]),
            .modifier(.command, isDown: true, held: both),
            .button(.right, .down, at: Self.point, count: 1, modifiers: both),
            .button(.right, .up, at: Self.point, count: 1, modifiers: both),
            .button(.right, .down, at: Self.point, count: 2, modifiers: both),
            .button(.right, .up, at: Self.point, count: 2, modifiers: both),
            .modifier(.command, isDown: false, held: [.shift]),
            .modifier(.shift, isDown: false, held: []),
            .keyWindow(false)
        ])
        #expect(stage.targets.allSatisfy { target in
            target == WindowTarget(process: 1, window: 7, origin: Point(x: 100, y: 50))
        })
    }
    
    @Test("the key window of the application in front is told nothing")
    func tellsTheKeyWindowNothing() async throws {
        // Given
        let stage = MacStage()
        stage.add(window: 7, of: 1, isKey: true)
        stage.front = 1
        
        // When
        try await stage.device().run(ClickOperator(window: 7, at: Self.point))
        
        // Then
        #expect(stage.sent == [
            .button(.left, .down, at: Self.point, count: 1, modifiers: []),
            .button(.left, .up, at: Self.point, count: 1, modifiers: [])
        ])
    }
    
    @Test("a key window behind another application is told, and so is one of an application in front with none")
    func tellsAWindowBehind() async throws {
        // Given
        let behind = MacStage()
        behind.add(window: 7, of: 1, isKey: true)
        behind.front = 2
        let keyless = MacStage()
        keyless.add(window: 7, of: 1)
        keyless.front = 1
        
        for stage in [behind, keyless] {
            // When
            try await stage.device().run(PressKeyOperator(window: 7, named: "A"))
            
            // Then
            #expect(stage.sent == [
                .keyWindow(true),
                .modifier(.shift, isDown: true, held: [.shift]),
                .key(0, isDown: true, modifiers: [.shift]),
                .key(0, isDown: false, modifiers: [.shift]),
                .modifier(.shift, isDown: false, held: []),
                .keyWindow(false)
            ])
        }
    }
    
    @Test("a drag goes in a straight line from one end to the other, and lets go there")
    func dragsInALine() async throws {
        // Given
        let stage = MacStage()
        stage.add(window: 7, of: 1, isKey: true)
        stage.front = 1
        let button = { (phase: WindowEvent.ButtonPhase, x: Double, y: Double) in
            WindowEvent.button(.left, phase, at: Point(x: x, y: y), count: 1, modifiers: [])
        }
        
        // When
        try await stage.device().run(
            DragPointerOperator(window: 7, from: Point(x: 0, y: 10), steps: [.move(to: Point(x: 40, y: 30), duration: 0.08)])
        )
        
        // Then
        #expect(stage.sent == [
            button(.down, 0, 10),
            button(.dragged, 10, 15),
            button(.dragged, 20, 20),
            button(.dragged, 30, 25),
            button(.dragged, 40, 30),
            button(.up, 40, 30)
        ])
    }
    
    @Test("a drag presses its button once, goes through every corner, and lets go at the last point it moved to")
    func dragsThroughCorners() async throws {
        // Given
        let stage = MacStage()
        stage.add(window: 7, of: 1, isKey: true)
        stage.front = 1
        let button = { (phase: WindowEvent.ButtonPhase, x: Double, y: Double) in
            WindowEvent.button(.middle, phase, at: Point(x: x, y: y), count: 1, modifiers: [])
        }
        
        // When
        try await stage.device().run(
            DragPointerOperator(
                window: 7,
                from: Point(x: 0, y: 0),
                steps: [
                    .move(to: Point(x: 20, y: 0), duration: 0.04),
                    .rest(duration: 0.01),
                    .move(to: Point(x: 20, y: 0), duration: 0.01),
                    .move(to: Point(x: 20, y: 10), duration: 0.02),
                    .rest(duration: 0.01)
                ],
                button: .middle
            )
        )
        
        // Then
        #expect(stage.sent == [
            button(.down, 0, 0),
            button(.dragged, 10, 0),
            button(.dragged, 20, 0),
            button(.dragged, 20, 10),
            button(.up, 20, 10)
        ])
    }
    
    @Test("a drag that only rests is its button pressed and let go of where it went down")
    func holdsAButton() async throws {
        // Given
        let stage = MacStage()
        stage.add(window: 7, of: 1, isKey: true)
        stage.front = 1
        
        // When
        try await stage.device().run(DragPointerOperator(window: 7, from: Self.point, steps: [.rest(duration: 0.01)]))
        
        // Then
        #expect(stage.sent == [
            .button(.left, .down, at: Self.point, count: 1, modifiers: []),
            .button(.left, .up, at: Self.point, count: 1, modifiers: [])
        ])
    }
    
    @Test("a point between the ends of a drag is in the window as they are")
    func refusesACornerOffTheWindow() async {
        // Given
        let stage = MacStage()
        stage.add(window: 7, of: 1)
        let sut = stage.device()
        
        // When
        let refusal = await #expect(throws: DigitError.self) {
            try await sut.run(DragPointerOperator(window: 7, from: Self.point, steps: [
                .move(to: Point(x: 400, y: 20), duration: 1), .move(to: Self.point, duration: 1)
            ]))
        }
        
        // Then
        #expect(refusal?.refusesArgument == true)
        #expect(refusal?.description.contains("off window 7") == true)
        #expect(stage.sent.isEmpty)
    }
    
    @Test("a scroll turns the wheel by all it was given and wakes no window with a press", arguments: [
        (0, 200), (-7, 0), (100, -250), (1, 1_000)
    ])
    func scrollsByAllOfIt(_ dx: Int, _ dy: Int) async throws {
        // Given
        let stage = MacStage()
        stage.add(window: 7, of: 1)
        
        // When
        try await stage.device().run(ScrollOperator(window: 7, at: Self.point, dx: dx, dy: dy))
        
        // Then
        var turned = (dx: 0, dy: 0)
        
        for case let .wheel(dx, dy, point, _) in stage.sent {
            turned = (turned.dx + dx, turned.dy + dy)
            #expect(abs(dx) <= 80 && abs(dy) <= 80 && point == Self.point)
        }
        #expect(turned == (dx, dy))
        #expect(stage.sent.first == .keyWindow(true) && stage.sent.last == .keyWindow(false))
        #expect(!stage.sent.contains { event in if case .button = event { true } else { false } })
    }
    
    @Test("a scroll holds its modifiers from before its first turn until after its last")
    func scrollsHoldingModifiers() async throws {
        // Given
        let stage = MacStage()
        stage.add(window: 7, of: 1, isKey: true)
        stage.front = 1
        
        // When
        try await stage.device().run(
            ScrollOperator(window: 7, at: Self.point, dx: 0, dy: 120, modifiers: [.command, .shift, .command])
        )
        
        // Then
        let turn = WindowEvent.wheel(dx: 0, dy: 60, at: Self.point, modifiers: [.command, .shift])
        
        #expect(stage.sent == [
            .modifier(.command, isDown: true, held: [.command]),
            .modifier(.shift, isDown: true, held: [.command, .shift]),
            turn,
            turn,
            .modifier(.shift, isDown: false, held: [.command]),
            .modifier(.command, isDown: false, held: [])
        ])
    }
    
    @Test("text goes a character at a time, a line break of any kind as return and a tab as tab")
    func insertsText() async throws {
        // Given
        let stage = MacStage()
        stage.add(window: 7, of: 1, isKey: true)
        stage.front = 1
        
        // When
        try await stage.device().run(InsertTextOperator(window: 7, "a가\r\n\n\r\t"))
        
        // Then
        let strike = { (code: UInt16) in
            [WindowEvent.key(code, isDown: true, modifiers: []), .key(code, isDown: false, modifiers: [])]
        }
        
        #expect(stage.sent == [
            .text("a", isDown: true), .text("a", isDown: false), .text("가", isDown: true), .text("가", isDown: false)
        ] + strike(36) + strike(36) + strike(36) + strike(48))
    }
    
    @Test("text stops once the person's keys go somewhere else, and only what was made key is told back", arguments: [
        // From another application to the window, or to another of its windows.
        (2, nil, 1, 7, false),
        (2, nil, 1, 8, false),
        // From the window to another of its windows, or to another application.
        (1, 7, 1, 8, false),
        (1, 7, 2, 7, false),
        // From an application with no key window to another of its windows, or to another application.
        (1, nil, 1, 8, false),
        (1, nil, 2, 7, true)
    ] as [(Int32, Int?, Int32, Int, Bool)])
    func stopsForThePerson(_ front: Int32, _ key: Int?, _ nextFront: Int32, _ nextKey: Int, _ isToldBack: Bool) async throws {
        // Given
        let stage = MacStage()
        stage.add(window: 7, of: 1, isKey: key == 7)
        stage.add(window: 8, of: 1)
        stage.front = front
        stage.reaction = { [unowned stage] event in
            guard event == .text("b", isDown: false) else { return }
            
            stage.makeKey(nextKey, of: 1)
            stage.front = nextFront
        }
        let sut = stage.device()
        
        // When
        let refusal = await #expect(throws: DigitError.self) { try await sut.run(InsertTextOperator(window: 7, "abc")) }
        
        // Then
        #expect(refusal?.refusesArgument == false)
        #expect(refusal?.description.hasPrefix("only part of the input was sent") == true)
        #expect(stage.sent == (key == 7 ? [] : [.keyWindow(true)]) + [
            .text("a", isDown: true), .text("a", isDown: false), .text("b", isDown: true), .text("b", isDown: false)
        ] + (isToldBack ? [.keyWindow(false)] : []))
    }
    
    @Test("a window behind is told back once the Mac is locked, and takes no more")
    func stopsForALock() async throws {
        // Given
        let stage = MacStage()
        stage.add(window: 7, of: 1)
        stage.front = 2
        stage.reaction = { [unowned stage] event in
            if event == .text("a", isDown: false) { stage.isLocked = true }
        }
        let sut = stage.device()
        
        // When
        let refusal = await #expect(throws: DigitError.self) { try await sut.run(InsertTextOperator(window: 7, "ab")) }
        
        // Then
        #expect(refusal?.refusesArgument == false)
        #expect(refusal?.description.contains("locked") == true)
        #expect(stage.sent == [
            .keyWindow(true), .text("a", isDown: true), .text("a", isDown: false), .keyWindow(false)
        ])
    }
    
    @Test("a drag the person comes in on lets go at the last point, and tells nothing back though the person has left")
    func aDragStopsForThePerson() async throws {
        // Given
        let stage = MacStage()
        stage.add(window: 7, of: 1)
        stage.front = 2
        stage.reaction = { [unowned stage] event in
            switch event {
            case .button(_, .dragged, _, _, _): stage.bringForward(1, keyWindow: 7)
            case .modifier(_, isDown: false, _): stage.front = 2
            default: break
            }
        }
        let sut = stage.device()
        
        // When
        await #expect(throws: DigitError.self) {
            try await sut.run(DragPointerOperator(
                window: 7,
                from: Point(x: 0, y: 0),
                steps: [.move(to: Point(x: 40, y: 0), duration: 0.08)],
                modifiers: [.option]
            ))
        }
        
        // Then
        #expect(stage.front == 2)
        #expect(stage.sent.suffix(3) == [
            .button(.left, .dragged, at: Point(x: 10, y: 0), count: 1, modifiers: [.option]),
            .button(.left, .up, at: Point(x: 10, y: 0), count: 1, modifiers: [.option]),
            .modifier(.option, isDown: false, held: [])
        ])
    }
    
    @Test("a click of which only the waking was sent is not told of as sent in part")
    func tellsWakingFromInput() async throws {
        // Given
        let stage = MacStage()
        stage.add(window: 7, of: 1)
        stage.add(window: 8, of: 1)
        stage.front = 2
        stage.reaction = { [unowned stage] event in
            if case .button(_, .up, _, _, _) = event { stage.bringForward(1, keyWindow: 8) }
        }
        let sut = stage.device()
        
        // When
        let refusal = await #expect(throws: DigitError.self) { try await sut.run(ClickOperator(window: 7, at: Self.point)) }
        
        // Then
        #expect(refusal?.description.hasPrefix("window 7 takes no input") == true)
        #expect(stage.sent == Self.waking)
    }
    
    @Test("a window the person comes to after the last of the input is not told back")
    func leavesThePersonsWindowKey() async throws {
        // Given
        let stage = MacStage()
        stage.add(window: 7, of: 1)
        stage.front = 2
        stage.reaction = { [unowned stage] event in
            if event == .text("a", isDown: false) { stage.bringForward(1, keyWindow: 7) }
        }
        
        // When
        try await stage.device().run(InsertTextOperator(window: 7, "a"))
        
        // Then
        #expect(stage.sent == [.keyWindow(true), .text("a", isDown: true), .text("a", isDown: false)])
    }
    
    @Test("a window that is key only by being told, of an application in front, is told back")
    func tellsBackWhatItMadeKey() async throws {
        // Given
        let stage = MacStage()
        stage.add(window: 7, of: 1)
        stage.front = 1
        stage.reaction = { [unowned stage] event in
            if event == .keyWindow(true) { stage.makeKey(7, of: 1) }
        }
        
        // When
        try await stage.device().run(InsertTextOperator(window: 7, "a"))
        
        // Then
        #expect(stage.sent == [
            .keyWindow(true), .text("a", isDown: true), .text("a", isDown: false), .keyWindow(false)
        ])
    }
    
    @Test("a key that opens another window is let go of, and is done")
    func aKeyCanOpenAWindow() async throws {
        // Given
        let stage = MacStage()
        stage.add(window: 7, of: 1, isKey: true)
        stage.front = 1
        stage.reaction = { [unowned stage] event in
            guard case .key(_, isDown: true, _) = event else { return }
            
            stage.add(window: 8, of: 1)
            stage.makeKey(8, of: 1)
        }
        
        // When
        try await stage.device().run(PressKeyOperator(window: 7, named: "n", modifiers: [.command]))
        
        // Then
        #expect(stage.sent == [
            .modifier(.command, isDown: true, held: [.command]),
            .key(45, isDown: true, modifiers: [.command]),
            .key(45, isDown: false, modifiers: [.command]),
            .modifier(.command, isDown: false, held: [])
        ])
    }
    
    @Test("a window that takes no input is refused, and is sent nothing", arguments: [
        "locked", "minimized", "hidden", "sibling", "function", "front"
    ])
    func refusesAWindow(_ reason: String) async {
        // Given
        let stage = MacStage()
        stage.isLocked = reason == "locked"
        stage.missingFunction = reason == "function" ? "CGEventSetWindowLocation" : nil
        stage.add(window: 7, of: 1, isShown: reason != "hidden" && reason != "minimized", isMinimized: reason == "minimized")
        
        if reason == "sibling" {
            stage.add(window: 8, of: 1, isKey: true)
            stage.front = 1
        }
        
        if reason == "front" { stage.front = nil }
        
        let sut = stage.device()
        
        // When
        let refusals = [
            await #expect(throws: DigitError.self) { try await sut.run(ClickOperator(window: 7, at: Self.point)) },
            await #expect(throws: DigitError.self) {
                try await sut.run(DragPointerOperator(window: 7, from: Self.point, steps: [.move(to: Point(x: 0, y: 0), duration: 1)]))
            },
            await #expect(throws: DigitError.self) {
                try await sut.run(ScrollOperator(window: 7, at: Self.point, dx: 0, dy: 1))
            },
            await #expect(throws: DigitError.self) { try await sut.run(PressKeyOperator(window: 7, named: "a")) },
            await #expect(throws: DigitError.self) { try await sut.run(InsertTextOperator(window: 7, "a")) }
        ]
        
        // Then
        #expect(refusals.allSatisfy { refusal in refusal?.refusesArgument == false })
        #expect(stage.sent.isEmpty)
    }
    
    @Test("a point off the window is the caller's to correct, and nothing is sent", arguments: [
        Point(x: -1, y: 0), Point(x: 400, y: 0), Point(x: 0, y: 300)
    ])
    func refusesAPointOffTheWindow(_ point: Point) async {
        // Given
        let stage = MacStage()
        stage.add(window: 7, of: 1)
        let sut = stage.device()
        
        // When
        let refusals = [
            await #expect(throws: DigitError.self) { try await sut.run(ClickOperator(window: 7, at: point)) },
            await #expect(throws: DigitError.self) {
                try await sut.run(DragPointerOperator(window: 7, from: Self.point, steps: [.move(to: point, duration: 1)]))
            },
            await #expect(throws: DigitError.self) { try await sut.run(ScrollOperator(window: 7, at: point, dx: 0, dy: 1)) }
        ]
        
        // Then
        #expect(refusals.allSatisfy { refusal in refusal?.refusesArgument == true })
        #expect(refusals.allSatisfy { refusal in refusal?.description.contains("off window 7") == true })
        #expect(stage.sent.isEmpty)
    }
    
    @Test("the pointer is refused in a window with a sheet on it, and an action reaches what is in the sheet")
    func aSheetTakesNoPointer() async throws {
        // Given
        let stage = MacStage()
        let frame = Element.Frame(x: 100, y: 50, width: 100, height: 100)
        let close = stage.node("AXButton", identifier: "close", frame: frame, actions: ["AXPress"])
        stage.add(window: 7, of: 1, elements: [
            stage.node("AXSheet", frame: frame, children: [close]),
            stage.node("AXButton", identifier: "under", frame: frame, actions: ["AXPress"])
        ])
        let sut = stage.device()
        
        // When
        let refusals = [
            await #expect(throws: DigitError.self) { try await sut.run(ClickOperator(window: 7, at: Self.point)) },
            await #expect(throws: DigitError.self) {
                try await sut.run(DragPointerOperator(window: 7, from: Self.point, steps: [.move(to: Point(x: 0, y: 0), duration: 1)]))
            },
            await #expect(throws: DigitError.self) { try await sut.run(ScrollOperator(window: 7, at: Self.point, dx: 0, dy: 1)) }
        ]
        try await sut.run(PerformActionOperator(window: 7, at: Self.point, action: "press"))
        
        // Then
        #expect(refusals.allSatisfy { refusal in refusal?.refusesArgument == false })
        #expect(refusals.allSatisfy { refusal in refusal?.description.contains("perform-action") == true })
        #expect(stage.sent.isEmpty)
        #expect(stage.performed == ["close AXPress"])
    }
    
    @Test("an item of an open menu is pressed off the window, and nothing under the menu is in its place")
    func pressesAnItemOfAMenu() async throws {
        // Given
        let stage = MacStage()
        let node = { (role: String, id: String, y: Double, height: Double, children: [AccessibilityNode]) in
            stage.node(
                role,
                identifier: id,
                frame: Element.Frame(x: 100, y: 50 + y, width: 100, height: height),
                actions: role == "AXMenu" ? [] : ["AXPress"],
                children: children
            )
        }
        stage.add(window: 7, of: 1, elements: [
            node("AXButton", "opener", 0, 20, [node("AXMenu", "menu", 20, 400, [node("AXMenuItem", "item", 380, 20, [])])]),
            node("AXButton", "under", 20, 100, [])
        ])
        let sut = stage.device()
        
        // When
        try await sut.run(PerformActionOperator(window: 7, at: Point(x: 10, y: 390), action: "press"))
        let refusals = [
            await #expect(throws: DigitError.self) {
                try await sut.run(PerformActionOperator(window: 7, at: Point(x: 10, y: 50), action: "press"))
            },
            await #expect(throws: DigitError.self) {
                try await sut.run(PerformActionOperator(window: 7, at: Point(x: 10, y: 500), action: "press"))
            }
        ]
        
        // Then
        #expect(stage.performed == ["item AXPress"])
        #expect(refusals.allSatisfy { refusal in refusal?.refusesArgument == false })
    }
    
    @Test("an action is done by the innermost element at the point that offers it, in a window that is not shown")
    func performsAnAction() async throws {
        // Given
        let stage = MacStage()
        let frame = Element.Frame(x: 100, y: 50, width: 100, height: 100)
        let own = "Name:Archive\nTarget:0x0\nSelector:(null)"
        let label = stage.node("AXStaticText", identifier: "label", frame: frame, actions: ["AXShowMenu"])
        let row = stage.node("AXRow", identifier: "row", frame: frame, actions: ["AXPress", own], children: [label])
        stage.add(
            window: 7,
            of: 1,
            isShown: false,
            isMinimized: true,
            elements: [stage.node("AXGroup", identifier: "group", frame: frame, actions: ["AXPress"], children: [row])]
        )
        let sut = stage.device()
        
        // When
        try await sut.run(PerformActionOperator(window: 7, at: Self.point, action: "press"))
        try await sut.run(PerformActionOperator(window: 7, at: Self.point, action: "Archive"))
        let refusal = await #expect(throws: DigitError.self) {
            try await sut.run(PerformActionOperator(window: 7, at: Self.point, action: "increment"))
        }
        stage.isLocked = true
        await #expect(throws: DigitError.self) {
            try await sut.run(PerformActionOperator(window: 7, at: Self.point, action: "press"))
        }
        
        // Then
        #expect(stage.performed == ["row AXPress", "row \(own)"])
        #expect(refusal?.refusesArgument == false)
        #expect(stage.sent.isEmpty)
    }
    
    @Test("a word of macOS is its own action, and of two the application gives one name neither is done")
    func refusesAnActionNamedTwice() async throws {
        // Given
        let stage = MacStage()
        let frame = Element.Frame(x: 100, y: 50, width: 100, height: 100)
        let own = ["press", "Archive", "Archive"].enumerated().map { index, name in "Name:\(name)\nTarget:0x\(index)" }
        let row = stage.node("AXRow", identifier: "row", frame: frame, actions: own + ["AXPress"])
        stage.add(
            window: 7,
            of: 1,
            elements: [stage.node("AXGroup", identifier: "group", frame: frame, actions: [own[1]], children: [row])]
        )
        let sut = stage.device()
        
        // When
        try await sut.run(PerformActionOperator(window: 7, at: Self.point, action: "press"))
        let refusal = await #expect(throws: DigitError.self) {
            try await sut.run(PerformActionOperator(window: 7, at: Self.point, action: "Archive"))
        }
        
        // Then
        #expect(stage.performed == ["row AXPress"])
        #expect(refusal?.description.contains("2 actions of that name") == true)
    }
    
    // MARK: - Public
    // MARK: - Private
}
