//
//  WindowActionTests.swift
//  EnactWarpTests
//
//  Created by JSilver on 12/25/26.
//

@testable import Digit
@testable import EnactWarp
import Foundation
import Testing
import Warp

@Suite("The verbs of a Mac act in the window they are given, or the one a snapshot was read in", .serialized)
struct WindowActionTests {
    // MARK: - Property
    /// What answers where `snapshotLiteral()` stands.
    private static let save = Element(
        label: "Save",
        role: .button,
        frame: Element.Frame(x: 100, y: 200, width: 80, height: 40),
        actions: ["press"]
    )
    
    private static let standing = snapshotLiteral(actions: ["press"], window: windowLiteral)
    
    // MARK: - Initializer
    // MARK: - Test
    @Test("each verb hands the Mac the operation its arguments say", arguments: [
        (
            "click",
            "{ on: \(standing) }",
            "ClickOperator(window: 7, point: Digit.Point(x: 140.0, y: 220.0), button: Digit.PointerButton.left, count: 1, modifiers: [])"
        ),
        (
            "click",
            "{ on: \(standing), at: { struct: { x: 0.25, y: 0.5 } }, modifiers: [ { case: shift } ] }",
            "ClickOperator(window: 7, point: Digit.Point(x: 120.0, y: 220.0), button: Digit.PointerButton.left, count: 1, modifiers: [Digit.Modifier.shift])"
        ),
        (
            "double_click",
            "{ on: \(standing) }",
            "ClickOperator(window: 7, point: Digit.Point(x: 140.0, y: 220.0), button: Digit.PointerButton.left, count: 2, modifiers: [])"
        ),
        (
            "right_click",
            "{ on: \(standing) }",
            "ClickOperator(window: 7, point: Digit.Point(x: 140.0, y: 220.0), button: Digit.PointerButton.right, count: 1, modifiers: [])"
        ),
        (
            "drag_pointer",
            "{ window: \(windowLiteral), points: [ { struct: { x: 0.25, y: 0.5 } }, { struct: { x: 0.5, y: 0.5 } } ], modifiers: [ { case: option } ] }",
            "DragPointerOperator(window: 7, path: Digit.GesturePath(start: Digit.Point(x: 100.0, y: 400.0), steps: [Digit.GestureStep.move(to: Digit.Point(x: 200.0, y: 400.0), duration: 0.5)]), "
                + "button: Digit.PointerButton.left, modifiers: [Digit.Modifier.option])"
        ),
        (
            "pointer_gesture",
            "{ window: \(windowLiteral), from: { struct: { x: 0.25, y: 0.5 } }, steps: [ { case: { rest: { duration: 0.6 } } }, "
                + "{ case: { move: { to: { struct: { x: 0.5, y: 0.5 } }, duration: 1 } } } ], button: { case: middle } }",
            "DragPointerOperator(window: 7, path: Digit.GesturePath(start: Digit.Point(x: 100.0, y: 400.0), steps: [Digit.GestureStep.rest(duration: 0.6), "
                + "Digit.GestureStep.move(to: Digit.Point(x: 200.0, y: 400.0), duration: 1.0)]), button: Digit.PointerButton.middle, modifiers: [])"
        ),
        (
            "pointer_gesture",
            "{ window: \(windowLiteral), from: { struct: { x: 0.25, y: 0.5 } }, steps: [ { case: { rest: { duration: 0.6 } } } ] }",
            "DragPointerOperator(window: 7, path: Digit.GesturePath(start: Digit.Point(x: 100.0, y: 400.0), steps: [Digit.GestureStep.rest(duration: 0.6)]), button: Digit.PointerButton.left, modifiers: [])"
        ),
        ("scroll_by", "{ on: \(standing), x: 0, y: 120 }", "ScrollOperator(window: 7, point: Digit.Point(x: 140.0, y: 220.0), dx: 0, dy: 120, modifiers: [])"),
        (
            "scroll_by",
            "{ on: \(standing), at: { struct: { x: 0, y: 1 } }, x: -30, y: 0 }",
            "ScrollOperator(window: 7, point: Digit.Point(x: 100.0, y: 240.0), dx: -30, dy: 0, modifiers: [])"
        ),
        (
            "scroll_by",
            "{ on: \(snapshotLiteral(role: "container", frame: (0, 700, 400, 400), window: windowLiteral)), x: 0, y: 1 }",
            "ScrollOperator(window: 7, point: Digit.Point(x: 200.0, y: 750.0), dx: 0, dy: 1, modifiers: [])"
        ),
        (
            "scroll_by",
            "{ on: \(standing), x: 0, y: 1, modifiers: [ { case: command } ] }",
            "ScrollOperator(window: 7, point: Digit.Point(x: 140.0, y: 220.0), dx: 0, dy: 1, modifiers: [Digit.Modifier.command])"
        ),
        (
            "press_key_in",
            "{ window: \(windowLiteral), key: Page Up, modifiers: [ { case: command } ] }",
            "PressKeyOperator(window: Optional(7), press: Digit.KeyPress(code: 75, shifted: false), modifiers: [Digit.Modifier.command])"
        ),
        ("insert_text", "{ window: \(windowLiteral), text: 안녕 }", "InsertTextOperator(window: 7, text: \"안녕\")"),
        (
            "perform_action",
            "{ on: \(standing), action: press }",
            "PerformActionOperator(window: Optional(7), point: Digit.Point(x: 140.0, y: 220.0), action: \"press\")"
        ),
        (
            "choose_menu",
            "{ bundle_id: com.example.notes, path: [ File, \"PDF…\" ] }",
            "ChooseMenuOperator(bundleID: \"com.example.notes\", path: [\"File\", \"PDF…\"])"
        )
    ] as [(String, String, String)])
    func eachVerbHandsTheMacItsOperation(_ verb: String, _ arguments: String, _ expected: String) async throws {
        // Given
        let sut = MacDeviceStage(elements: [Self.save])
        
        // When
        let result = try await sut.run(verbCall(verb, arguments))
        
        // Then
        #expect(result == .null)
        #expect(sut.backend.performed.map(String.init(describing:)) == [expected])
        #expect(sut.backend.read.allSatisfy { window in window == 7 })
    }
    
    @Test("a verb aimed by a snapshot does nothing where it would not land on it", arguments: [
        ("click", "{ on: \(snapshotLiteral()) }", "in no window"),
        ("double_click", "{ on: \(snapshotLiteral()) }", "in no window"),
        ("right_click", "{ on: \(snapshotLiteral()) }", "in no window"),
        ("scroll_by", "{ on: \(snapshotLiteral()), x: 0, y: 1 }", "in no window"),
        ("perform_action", "{ on: \(snapshotLiteral(actions: ["press"])), action: press }", "in no window"),
        ("click", "{ on: \(snapshotLiteral(enabled: false, window: windowLiteral)) }", "not enabled"),
        ("click", "{ on: \(snapshotLiteral(frame: (100, 200, 0, 40), window: windowLiteral)) }", "no width"),
        ("click", "{ on: \(snapshotLiteral(frame: (390, 200, 80, 40), window: windowLiteral)) }", "off the window"),
        ("click", "{ on: \(snapshotLiteral(frame: (0, 600, 80, 40), window: windowLiteral)) }", "nothing answers"),
        ("click", "{ on: \(snapshotLiteral(frame: (120, 210, 20, 20), window: windowLiteral)) }", "'Save' answers"),
        ("perform_action", "{ on: \(standing), action: show-menu }", "offers: press"),
        ("perform_action", "{ on: \(snapshotLiteral(frame: (0, 900, 80, 40), actions: ["press"], window: windowLiteral)), action: press }", "nothing answers"),
        ("perform_action", "{ on: \(snapshotLiteral(actions: ["press"], enabled: false, window: windowLiteral)), action: press }", "not enabled"),
        ("scroll_by", "{ on: \(snapshotLiteral(frame: (0, 800, 80, 40), window: windowLiteral)), x: 0, y: 1 }", "off the window"),
        ("scroll_by", "{ on: \(snapshotLiteral(frame: (0, 700, 80, 400), window: windowLiteral)), at: { struct: { x: 0, y: 1 } }, x: 0, y: 1 }", "off the window")
    ])
    func aMissIsUnfit(_ verb: String, _ arguments: String, _ detail: String) async throws {
        // Given
        let sut = MacDeviceStage(elements: [Self.save])
        
        // When
        let refusal = try #require(await #expect(throws: StepFailure.self) { _ = try await sut.run(verbCall(verb, arguments)) })
        
        // Then
        #expect(refusal.kind == .referenceUnfit)
        #expect(refusal.detail.contains(detail), "\(refusal.detail)")
        #expect(sut.backend.performed.isEmpty)
    }
    
    @Test("drag_pointer goes through its points as drag_path does, and lets go without a rest at the last")
    func aDragGoesThroughItsPoints() async throws {
        // Given
        let points = "[ { struct: { x: 0, y: 0 } }, { struct: { x: 0.5, y: 0 } }, { struct: { x: 0.5, y: 0.75 } } ]"
        let mac = MacDeviceStage(elements: [])
        let phone = try DeviceStage()
        
        // When
        _ = try await mac.run(verbCall("drag_pointer", "{ window: \(windowLiteral), points: \(points), duration: 1, button: { case: right } }"))
        _ = try await phone.run(verbCall("drag_path", "{ points: \(points), duration: 1 }"))
        
        // Then
        let drag = try #require(mac.backend.performed.first as? DragPointerOperator)
        let gesture = try #require(phone.backend.performed.first as? GestureOperator)
        
        #expect(mac.backend.performed.count == 1)
        #expect(drag.button == .right)
        #expect(drag.path.start == gesture.path.start)
        #expect(drag.path.steps.count == 3)
        #expect(drag.path.steps == Array(gesture.path.steps.dropLast()))
    }
    
    @Test("perform_action reaches an item of a menu that hangs out of the window, which a click does not")
    func anItemOffTheWindowIsReached() async throws {
        // Given
        let frame = Element.Frame(x: 100, y: 900, width: 80, height: 20)
        let sut = MacDeviceStage(elements: [Element(label: "PDF…", role: .button, frame: frame, actions: ["press"])])
        let item = snapshotLiteral(frame: (100, 900, 80, 20), actions: ["press"], window: windowLiteral)
        
        // When
        _ = try await sut.run(verbCall("perform_action", "{ on: \(item), action: press }"))
        let refusal = await #expect(throws: StepFailure.self) { _ = try await sut.run(verbCall("click", "{ on: \(item) }")) }
        
        // Then
        #expect(refusal?.kind == .referenceUnfit)
        #expect(sut.backend.performed.map(String.init(describing:)) == [
            "PerformActionOperator(window: Optional(7), point: Digit.Point(x: 140.0, y: 910.0), action: \"press\")"
        ])
    }
    
    @Test("scroll_by does not build without both ways it scrolls", arguments: ["", ", x: 1", ", y: 1"])
    func aWheelIsGivenBothWays(_ ways: String) async throws {
        // Given
        let sut = MacDeviceStage(elements: [Self.save])
        
        // When
        let refusal = await #expect(throws: (any Error).self) {
            _ = try await sut.run(verbCall("scroll_by", "{ on: \(Self.standing)\(ways) }"))
        }
        
        // Then
        #expect(refusal != nil && !(refusal is StepFailure))
        #expect(sut.backend.performed.isEmpty)
    }
    
    @Test("what an operation cannot take is refused as an argument, and nothing is sent", arguments: [
        ("scroll_by", "{ on: \(standing), x: 0, y: 0 }", nil),
        ("scroll_by", "{ on: \(standing), x: 0, y: 10001 }", nil),
        ("insert_text", "{ window: \(windowLiteral), text: \"\" }", nil),
        ("press_key_in", "{ window: \(windowLiteral), key: nokey }", nil),
        ("choose_menu", "{ bundle_id: com.example.notes, path: [] }", nil),
        ("windows", "{ bundle_id: \"\" }", "\"Array<Enact.Window>\""),
        ("drag_pointer", "{ window: \(windowLiteral), points: [ { struct: { x: 0.5, y: 0.5 } }, { struct: { x: 0.5, y: 0.5 } } ] }", nil),
        ("drag_pointer", "{ window: \(windowLiteral), points: [ { struct: { x: 0.5, y: 0.5 } } ] }", nil),
        ("drag_pointer", "{ window: \(windowLiteral), points: [ { struct: { x: 0.25, y: 0.5 } }, { struct: { x: 0.5, y: 0.5 } } ], duration: 0 }", nil),
        ("pointer_gesture", "{ window: \(windowLiteral), from: { struct: { x: 0.5, y: 0.5 } }, steps: [] }", nil),
        ("element_in", "{ window: \(windowLiteral), at: { struct: { x: 1.5, y: 0.5 } } }", "\"Enact.Snapshot?\""),
        ("screenshot_of", "{ window: \(windowLiteral), name: a/b }", "String")
    ] as [(String, String, String?)])
    func anUnfitValueIsRefused(_ verb: String, _ arguments: String, _ returned: String?) async throws {
        // Given
        let sut = MacDeviceStage(elements: [Self.save])
        
        // When
        let refusal = await #expect(throws: StepFailure.self) {
            _ = try await sut.run(verbCall(verb, arguments, returns: returned))
        }
        
        // Then
        #expect(try #require(refusal).kind == .argumentRefused)
        #expect(!sut.backend.performed.contains { operation in !(operation is ScreenshotOperator) })
    }
    
    @Test("a look at a window reads it once, and every snapshot of it says which window it is of")
    func aLookIsOfItsWindow() async throws {
        // Given
        let sut = MacDeviceStage(elements: [
            Element(role: .container, frame: Element.Frame(x: 0, y: 0, width: 400, height: 800), children: [Self.save])
        ])
        
        // When
        let result = try await sut.run(verbCall("look_at", "{ window: \(windowLiteral) }", returns: "Enact.Screen"))
        
        // Then
        guard case let .struct(screen) = result else {
            Issue.record("\(result) is not a screen")
            
            return
        }
        
        let window = WindowSnapshot(RecordingMac.window)
        let seen = try [Snapshot](try #require(screen["elements"]))
        
        #expect(screen["width"] == .double(400))
        #expect(screen["height"] == .double(800))
        #expect(try WindowSnapshot(try #require(screen["window"])) == window)
        #expect(seen.map(\.label) == [nil, "Save"])
        #expect(seen.map(\.indexPath) == [[0], [0, 0]])
        #expect(seen.allSatisfy { snapshot in snapshot.window == window })
        #expect(sut.backend.read == [7, 7])
    }
    
    @Test("element_in reads what answers at a point of its window, in that window and in no look, or none", arguments: [
        ("{ x: 0.35, y: 0.27 }", "Save"),
        ("{ x: 0, y: 0 }", nil)
    ])
    func anElementIsReadAtAPoint(_ point: String, _ label: String?) async throws {
        // Given
        let sut = MacDeviceStage(elements: [Self.save])
        
        // When
        let result = try await sut.run(
            verbCall("element_in", "{ window: \(windowLiteral), at: { struct: \(point) } }", returns: "\"Enact.Snapshot?\"")
        )
        
        // Then
        let hit = result == .null ? nil : try Snapshot(result)
        
        #expect(hit?.label == label)
        #expect(hit?.indexPath == (label == nil ? nil : []))
        #expect(hit?.window?.number == (label == nil ? nil : 7))
    }
    
    @Test("windows gives each window as it was, those of one application or of every one", arguments: [
        ("{ bundle_id: com.example.notes }", "ListWindowsOperator(bundleID: Optional(\"com.example.notes\"))"),
        (nil, "ListWindowsOperator(bundleID: nil)")
    ])
    func windowsAreListed(_ arguments: String?, _ expected: String) async throws {
        // Given
        let sut = MacDeviceStage()
        
        // When
        let result = try await sut.run(verbCall("windows", arguments, returns: "\"Array<Enact.Window>\""))
        
        // Then
        guard case let .array(items) = result else {
            Issue.record("\(result) is not a list")
            
            return
        }
        
        let windows = try items.map(WindowSnapshot.init)
        
        #expect(windows.map(\.number) == [7, 9])
        #expect(windows.map(\.bundleID) == ["com.example.notes", nil])
        #expect(windows.map(\.title) == ["Notes", nil])
        #expect(windows.map(\.isMinimized) == [false, true])
        #expect(windows.map(\.isShown) == [true, false])
        #expect(windows.map(\.isKeyWindow) == [false, true])
        #expect(windows.first?.frame == RecordingMac.window.frame)
        #expect(sut.backend.performed.map(String.init(describing:)) == [expected])
    }
    
    @Test("menu_items gives each item by the titles that lead to it")
    func menuItemsAreListed() async throws {
        // Given
        let sut = MacDeviceStage()
        
        // When
        let result = try await sut.run(verbCall("menu_items", "{ bundle_id: com.example.notes }", returns: "\"Array<Enact.MenuItem>\""))
        
        // Then
        guard case let .array(items) = result, case let .struct(first)? = items.first, case let .struct(last)? = items.last else {
            Issue.record("\(result) is not a list of items")
            
            return
        }
        
        #expect(items.count == 2)
        #expect(last["path"] == .array([.string("File"), .string("Export"), .string("PDF…")]))
        #expect(last["enabled"] == .bool(false))
        #expect(first["mark"] == .null)
        #expect(last["mark"] == .string("✓"))
    }
    
    @Test("screenshot_of keeps the picture of its window in the out dir", arguments: [("{ window: \(windowLiteral), name: notes }", "notes.png"), ("{ window: \(windowLiteral) }", "shot.png")])
    func aWindowIsPictured(_ arguments: String, _ file: String) async throws {
        // Given
        let sut = MacDeviceStage()
        
        // When
        let result = try await sut.run(verbCall("screenshot_of", arguments, returns: "String"))
        
        // Then
        guard case let .string(path) = result else {
            Issue.record("\(result) is not a path")
            
            return
        }
        
        #expect(URL(fileURLWithPath: path).lastPathComponent == file)
        #expect(sut.backend.performed.map(String.init(describing:)) == ["ScreenshotOperator(window: Optional(7), format: Digit.ImageFormat.png)"])
    }
    
    @Test("record_of keeps the video of its window while its body runs, inside another as well, and returns the body's result")
    func aWindowIsRecorded() async throws {
        // Given
        let sut = MacDeviceStage()
        let inner = "{ call: { procedure: record_of, arguments: { window: \(windowLiteral), name: walk, body: { closure: { returns: Int, result: 3 } } } } }"
        
        // When
        let result = try await sut.run(
            verbCall("record_of", "{ window: \(windowLiteral), body: { closure: { returns: Int, result: \(inner) } } }", returns: "Int")
        )
        
        // Then
        let landed = sut.environment.recordings.landed.map { path in URL(fileURLWithPath: path).lastPathComponent }
        
        #expect(result == .int(3))
        #expect(landed == ["walk.mp4", "video.mp4"])
        #expect(sut.backend.performed.compactMap { operation in (operation as? RecordVideoOperator)?.window } == [7, 7])
    }
    
    @Test("a window that closes loses its video, and the call fails once its body went well")
    func aClosedWindowLosesItsVideo() async throws {
        // Given
        let sut = MacDeviceStage()
        sut.backend.isWindowClosing = true
        
        // When
        let refusal = await #expect(throws: StepFailure.self) {
            try await sut.run(verbCall("record_of", "{ window: \(windowLiteral), body: { closure: { returns: Int, result: 3 } } }", returns: "Int"))
        }
        
        // Then
        #expect(refusal?.kind == .recordingFailed)
        #expect(sut.environment.recordings.landed.isEmpty)
        #expect(sut.environment.recordings.lost.map(\.reason).count == 1)
    }
    
    // MARK: - Public
    // MARK: - Private
}
