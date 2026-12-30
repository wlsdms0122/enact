//
//  InputActionTests.swift
//  EnactWarpTests
//
//  Created by JSilver on 10/31/26.
//

@testable import Digit
@testable import EnactWarp
import Foundation
import Testing
import Warp

@Suite("Input verbs press, type and stroke where their arguments say")
struct InputActionTests {
    // MARK: - Property
    /// What answers where `snapshotLiteral()` stands.
    private let save = Element(label: "Save", role: .button, frame: Element.Frame(x: 100, y: 200, width: 80, height: 40))
    
    // MARK: - Initializer
    // MARK: - Test
    @Test("each input verb hands the device the operation its arguments say", arguments: [
        ("tap", "{ on: \(snapshotLiteral()) }", "TapOperator(point: Digit.Point(x: 140.0, y: 220.0))"),
        (
            "perform_action",
            "{ on: \(snapshotLiteral(actions: ["Archive"])), action: Archive }",
            "PerformActionOperator(window: nil, point: Digit.Point(x: 140.0, y: 220.0), action: \"Archive\")"
        ),
        (
            "tap",
            "{ on: \(snapshotLiteral()), at: { struct: { x: 0.25, y: 1 } } }",
            "TapOperator(point: Digit.Point(x: 120.0, y: 240.0))"
        ),
        ("tap_point", "{ at: { struct: { x: 0.25, y: 0.5 } } }", "TapOperator(point: Digit.Point(x: 100.0, y: 400.0))"),
        ("long_press", "{ on: \(snapshotLiteral()) }", "LongPressOperator(point: Digit.Point(x: 140.0, y: 220.0), duration: 0.5)"),
        ("type_text", "{ text: hello }", "TypeTextOperator(text: \"hello\")"),
        (
            "move_slider",
            "{ on: \(snapshotLiteral(role: "slider", value: "50%", track: (100, 210, 200, 20))), value: 0.75 }",
            "MoveSliderOperator(frame: Digit.Element.Frame(x: 100.0, y: 210.0, width: 200.0, height: 20.0), from: 0.5, to: 0.75, duration: 0.4)"
        ),
        (
            "move_slider",
            "{ on: \(snapshotLiteral(role: "slider", value: "50 %", track: (100, 210, 200, 20))), value: 0.75 }",
            "MoveSliderOperator(frame: Digit.Element.Frame(x: 100.0, y: 210.0, width: 200.0, height: 20.0), from: 0.5, to: 0.75, duration: 0.4)"
        ),
        (
            "move_slider",
            "{ on: \(snapshotLiteral(role: "slider", value: "50\u{00A0}%", track: (100, 210, 200, 20))), value: 0.75 }",
            "MoveSliderOperator(frame: Digit.Element.Frame(x: 100.0, y: 210.0, width: 200.0, height: 20.0), from: 0.5, to: 0.75, duration: 0.4)"
        ),
        (
            "press_key",
            "{ key: return, modifiers: [ { case: command }, { case: shift } ] }",
            "PressKeyOperator(window: nil, press: Digit.KeyPress(code: 40, shifted: false), modifiers: [Digit.Modifier.command, Digit.Modifier.shift])"
        ),
        ("press_button", "{ button: { case: applePay } }", "PressButtonOperator(button: Digit.Button.applePay)"),
        ("long_press_button", "{ button: { case: side } }", "LongPressButtonOperator(button: Digit.Button.side, duration: 1.0)"),
        (
            "two_finger_drag",
            "{ first: { struct: { from: { struct: { x: 0.5, y: 0.5 } }, to: { struct: { x: 0.25, y: 0.5 } } } }, second: { struct: { from: { struct: { x: 0.75, y: 0.5 } }, to: { struct: { x: 1, y: 0.5 } } } } }",
            "TwoFingerDragOperator(first: Digit.FingerPath(start: Digit.Point(x: 200.0, y: 400.0), end: Digit.Point(x: 100.0, y: 400.0)), second: Digit.FingerPath(start: Digit.Point(x: 300.0, y: 400.0), end: Digit.Point(x: 400.0, y: 400.0)), duration: 0.5)"
        ),
        (
            "gesture",
            "{ from: { struct: { x: 0.5, y: 0.5 } }, steps: [ { case: { rest: { duration: 0.6 } } }, { case: { move: { to: { struct: { x: 0.25, y: 0.5 } }, duration: 1 } } } ] }",
            "GestureOperator(path: Digit.GesturePath(start: Digit.Point(x: 200.0, y: 400.0), steps: [Digit.GestureStep.rest(duration: 0.6), Digit.GestureStep.move(to: Digit.Point(x: 100.0, y: 400.0), duration: 1.0)]))"
        ),
        (
            "swipe",
            "{ direction: { case: up } }",
            "SwipeOperator(stroke: Digit.Stroke(start: Digit.Point(x: 200.0, y: 640.0), end: Digit.Point(x: 200.0, y: 160.0), duration: 0.2))"
        ),
        (
            "swipe_between",
            "{ from: { struct: { x: 0.5, y: 0.9 } }, to: { struct: { x: 0.5, y: 0.1 } } }",
            "SwipeOperator(stroke: Digit.Stroke(start: Digit.Point(x: 200.0, y: 720.0), end: Digit.Point(x: 200.0, y: 80.0), duration: 0.2))"
        ),
        (
            "swipe_on",
            "{ on: \(snapshotLiteral()), direction: { case: up } }",
            "SwipeOperator(stroke: Digit.Stroke(start: Digit.Point(x: 140.0, y: 232.0), end: Digit.Point(x: 140.0, y: 208.0), duration: 0.2))"
        ),
        (
            "swipe_on",
            "{ on: \(snapshotLiteral(frame: (0, 700, 400, 200))), direction: { case: up } }",
            "SwipeOperator(stroke: Digit.Stroke(start: Digit.Point(x: 200.0, y: 779.0), end: Digit.Point(x: 200.0, y: 720.0), duration: 0.2))"
        ),
        (
            "drag_on",
            "{ on: \(snapshotLiteral(frame: (0, 700, 400, 200))), direction: { case: up } }",
            "DragOperator(stroke: Digit.Stroke(start: Digit.Point(x: 200.0, y: 779.0), end: Digit.Point(x: 200.0, y: 720.0), duration: 0.2))"
        ),
        (
            "drag_on",
            "{ on: \(snapshotLiteral(frame: (100, 300, 80, 20))), direction: { case: up } }",
            "DragOperator(stroke: Digit.Stroke(start: Digit.Point(x: 140.0, y: 316.0), end: Digit.Point(x: 140.0, y: 304.0), duration: 0.2))"
        ),
        (
            "drag_toward",
            "{ on: \(snapshotLiteral(frame: (0, 100, 400, 600))), element: \(snapshotLiteral(frame: (500, 300, 80, 40))) }",
            "DragOperator(stroke: Digit.Stroke(start: Digit.Point(x: 320.0, y: 400.0), end: Digit.Point(x: 80.0, y: 400.0), duration: 0.2))"
        ),
        (
            "drag",
            "{ from: { struct: { x: 0, y: 0 } }, to: { struct: { x: 1, y: 1 } }, duration: 1 }",
            "DragOperator(stroke: Digit.Stroke(start: Digit.Point(x: 0.0, y: 0.0), end: Digit.Point(x: 400.0, y: 800.0), duration: 1.0))"
        ),
        ("respond_biometric", nil, "RespondBiometricOperator(outcome: Digit.BiometricOutcome.match)")
    ])
    func eachVerbHandsTheDeviceItsOperation(_ procedure: String, _ arguments: String?, _ expected: String) async throws {
        // Given
        let sut = try DeviceStage(elements: [save])
        
        // When
        let result = try await sut.run(verbCall(procedure, arguments))
        
        // Then
        #expect(result == .null)
        #expect(sut.backend.performed.map(String.init(describing:)) == [expected])
    }
    
    @Test("a point is fractions from 0 to 1", arguments: [
        ("tap", "{ on: \(snapshotLiteral()), at: { struct: { x: 1.5, y: 0.5 } } }"),
        ("swipe_between", "{ from: { struct: { x: -0.1, y: 0 } }, to: { struct: { x: 1, y: 1 } } }")
    ])
    func aPointOutsideIsRefused(_ procedure: String, _ arguments: String) async throws {
        // Given
        let sut = try DeviceStage()
        
        // When
        let refusal = await #expect(throws: StepFailure.self) {
            _ = try await sut.run(verbCall(procedure, arguments))
        }
        
        // Then
        #expect(try #require(refusal).kind == .argumentRefused)
        #expect(sut.backend.performed.isEmpty)
    }
    
    @Test("a key the keyboard does not have is refused with the keys there are")
    func anUnknownKeyNamesTheKeysThereAre() async throws {
        // Given
        let sut = try DeviceStage()
        
        // When
        let refusal = await #expect(throws: StepFailure.self) {
            _ = try await sut.run(verbCall("press_key", "{ key: hyper }"))
        }
        
        // Then
        let failure = try #require(refusal)
        
        #expect(failure.kind == .argumentRefused)
        #expect(failure.detail.contains("page-up"), "\(failure.detail)")
    }
    
    @Test("a word its set does not have is refused by the build, and the device is not touched", arguments: [
        ("press_button", "{ button: { case: hoem } }"),
        ("swipe", "{ direction: { case: north } }"),
        ("reset_privacy", "{ service: [ { case: phots } ] }")
    ])
    func anUnknownWordIsRefusedByTheBuild(_ procedure: String, _ arguments: String) async throws {
        // Given
        let sut = try DeviceStage()
        
        // When / Then
        await #expect(throws: BuildRefused.self) {
            _ = try await sut.run(verbCall(procedure, arguments))
        }
        #expect(sut.backend.performed.isEmpty)
    }
    
    @Test("a pinch parts or nears two fingers about the middle of what the screen shows, by its scale and across three fifths of it at most", arguments: [2, 0.5, 20])
    func aPinchIsByItsScale(_ scale: Double) async throws {
        // Given
        let sut = try DeviceStage()
        
        // When
        _ = try await sut.run(verbCall("pinch", "{ on: \(snapshotLiteral(frame: (0, 600, 400, 400))), scale: \(scale) }"))
        
        // Then
        let pinch = try #require(sut.backend.performed.first as? TwoFingerDragOperator)
        let start = pinch.second.start.x - pinch.first.start.x
        let end = pinch.second.end.x - pinch.first.end.x
        
        #expect(abs(end / start - scale) < 1e-9)
        #expect(abs(max(start, end) - 240) < 1e-9)
        #expect(abs((pinch.first.start.x + pinch.second.start.x) / 2 - 200) < 1e-9)
        #expect([pinch.first.start, pinch.first.end, pinch.second.start, pinch.second.end].allSatisfy { point in point.y == 700 })
    }
    
    @Test("a pinch over what the edge of the screen cuts is measured by the width it shows")
    func aPinchIsByTheWidthShown() async throws {
        // Given
        let sut = try DeviceStage()
        
        // When
        _ = try await sut.run(verbCall("pinch", "{ on: \(snapshotLiteral(frame: (200, 100, 400, 200))), scale: 2 }"))
        
        // Then
        let pinch = try #require(sut.backend.performed.first as? TwoFingerDragOperator)
        
        #expect(abs(pinch.second.end.x - pinch.first.end.x - 120) < 1e-9)
        #expect(abs((pinch.first.end.x + pinch.second.end.x) / 2 - 300) < 1e-9)
    }
    
    @Test("a pinch by no scale is refused, and the device is not touched", arguments: [0.0, -1, 1])
    func aPinchByNoScaleIsRefused(_ scale: Double) async throws {
        // Given
        let sut = try DeviceStage()
        
        // When
        let refusal = await #expect(throws: StepFailure.self) {
            _ = try await sut.run(verbCall("pinch", "{ on: \(snapshotLiteral()), scale: \(scale) }"))
        }
        
        // Then
        #expect(try #require(refusal).kind == .argumentRefused)
        #expect(sut.backend.performed.isEmpty)
    }
    
    @Test("a press on a disabled snapshot, or one landing off the screen, is refused, and the device is not touched", arguments: [
        ("tap", "{ on: \(snapshotLiteral(enabled: false)) }", "not enabled"),
        ("tap", "{ on: \(snapshotLiteral(frame: (100, 900, 80, 40))) }", "off the screen"),
        ("tap", "{ on: \(snapshotLiteral(frame: (380, 200, 80, 40))), at: { struct: { x: 0.75, y: 0.5 } } }", "off the screen"),
        ("long_press", "{ on: \(snapshotLiteral(frame: (100, -100, 80, 40))) }", "off the screen"),
        ("perform_action", "{ on: \(snapshotLiteral(frame: (100, 900, 80, 40), actions: ["Archive"])), action: Archive }", "off the screen"),
        ("perform_action", "{ on: \(snapshotLiteral(actions: ["Archive"], enabled: false)), action: Archive }", "not enabled"),
        ("perform_action", "{ on: \(snapshotLiteral(actions: ["Archive"])), action: press }", "offers: Archive"),
        ("perform_action", "{ on: \(snapshotLiteral(actions: ["press"], window: windowLiteral)), action: press }", "in a window"),
        ("swipe_on", "{ on: \(snapshotLiteral(frame: (0, 900, 400, 200))), direction: { case: up } }", "off the screen"),
        ("drag_on", "{ on: \(snapshotLiteral(frame: (0, 900, 400, 200))), direction: { case: up } }", "off the screen"),
        ("drag_on", "{ on: \(snapshotLiteral(frame: (0, 770, 400, 30))), direction: { case: up } }", "clear of the edge"),
        ("drag_on", "{ on: \(snapshotLiteral(frame: (100, 300, 80, 10))), direction: { case: up } }", "too little"),
        ("swipe_on", "{ on: \(snapshotLiteral(frame: (100, 300, 10, 80))), direction: { case: left } }", "too little"),
        (
            "drag_toward",
            "{ on: \(snapshotLiteral(frame: (0, 900, 400, 200))), element: \(snapshotLiteral(frame: (10, 1000, 80, 40))) }",
            "off the screen"
        ),
        ("pinch", "{ on: \(snapshotLiteral(frame: (0, 900, 400, 200))), scale: 2 }", "off the screen"),
        ("tap", "{ on: \(snapshotLiteral(frame: (0, 0, 0, 0))) }", "no width or no height"),
        ("long_press", "{ on: \(snapshotLiteral(frame: (0, 0, 0, 0))) }", "no width or no height"),
        ("swipe_on", "{ on: \(snapshotLiteral(frame: (0, 0, 0, 0))), direction: { case: up } }", "off the screen"),
        ("pinch", "{ on: \(snapshotLiteral(frame: (0, 0, 0, 0))), scale: 2 }", "off the screen"),
        (
            "drag_toward",
            "{ on: \(snapshotLiteral(frame: (0, 100, 400, 600))), element: \(snapshotLiteral(frame: (0, 0, 0, 0))) }",
            "no width or no height"
        )
    ])
    func anUnfitPressIsRefused(_ procedure: String, _ arguments: String, _ said: String) async throws {
        // Given
        let sut = try DeviceStage()
        
        // When
        let refusal = await #expect(throws: StepFailure.self) {
            _ = try await sut.run(verbCall(procedure, arguments))
        }
        
        // Then
        let failure = try #require(refusal)
        
        #expect(failure.kind == .referenceUnfit)
        #expect(failure.detail.contains(said), "\(failure.detail)")
        #expect(sut.backend.performed.isEmpty)
    }
    
    @Test("drag_toward makes no stroke for an element already inside, or one whose move is too short to be read as a drag", arguments: [
        (10.0, 300.0, 80.0, 40.0),
        (10.0, 97.0, 80.0, 590.0)
    ])
    func aNeedlessDragIsNotMade(_ x: Double, _ y: Double, _ width: Double, _ height: Double) async throws {
        // Given
        let sut = try DeviceStage()
        let element = snapshotLiteral(frame: (x, y, width, height))
        
        // When
        let result = try await sut.run(
            verbCall("drag_toward", "{ on: \(snapshotLiteral(frame: (0, 100, 400, 600))), element: \(element) }")
        )
        
        // Then
        #expect(result == .null)
        #expect(sut.backend.performed.isEmpty)
    }
    
    @Test("a press far past any screen is refused as one off the screen")
    func aPressFarOffTheScreenIsRefused() async throws {
        // Given
        let sut = try DeviceStage()
        
        // When
        let refusal = await #expect(throws: StepFailure.self) {
            _ = try await sut.run(verbCall("tap", "{ on: \(snapshotLiteral(frame: (1e19, 200, 80, 40))) }"))
        }
        
        // Then
        #expect(try #require(refusal).kind == .referenceUnfit)
    }
    
    @Test("a press is refused where an element other than its snapshot, or none, answers, and the device is not touched", arguments: [
        ("tap", [Element(label: "Pay", role: .button, frame: Element.Frame(x: 100, y: 210, width: 80, height: 40))], "'Pay' answers there"),
        ("tap", [Element(label: "Sheet", role: .container, frame: Element.Frame(x: 90, y: 190, width: 100, height: 60))], "'Sheet' answers there"),
        ("long_press", [], "nothing answers there")
    ])
    func aPressWhereAnotherElementAnswersIsRefused(_ procedure: String, _ elements: [Element], _ said: String) async throws {
        // Given
        let sut = try DeviceStage(elements: elements)
        
        // When
        let refusal = await #expect(throws: StepFailure.self) {
            _ = try await sut.run(verbCall(procedure, "{ on: \(snapshotLiteral()) }"))
        }
        
        // Then
        let failure = try #require(refusal)
        
        #expect(failure.kind == .referenceUnfit)
        #expect(failure.detail.contains(said), "\(failure.detail)")
        #expect(sut.backend.performed.isEmpty)
    }
    
    @Test("a press is refused where what answers has no width or height, as nothing says it is inside the snapshot")
    func aPressWhereAnUnplacedElementAnswersIsRefused() async throws {
        // Given
        let sut = try DeviceStage(elements: [
            Element(label: "Unplaced", role: .text, frame: Element.Frame(x: 0, y: 0, width: 0, height: 0))
        ])
        let arguments = "{ on: \(snapshotLiteral(frame: (0, 0, 400, 400))), at: { struct: { x: 0, y: 0 } } }"
        
        // When
        let refusal = await #expect(throws: StepFailure.self) {
            _ = try await sut.run(verbCall("tap", arguments))
        }
        
        // Then
        #expect(try #require(refusal).kind == .referenceUnfit)
        #expect(sut.backend.performed.isEmpty)
    }
    
    @Test("a press lands where an element inside its snapshot answers")
    func aPressLandsOnWhatItsSnapshotHolds() async throws {
        // Given
        let sut = try DeviceStage(elements: [
            Element(
                label: "Save",
                role: .button,
                frame: Element.Frame(x: 100, y: 200, width: 80, height: 40),
                children: [Element(label: "Save", role: .text, frame: Element.Frame(x: 120, y: 210, width: 40, height: 20))]
            )
        ])
        
        // When
        _ = try await sut.run(verbCall("tap", "{ on: \(snapshotLiteral()) }"))
        
        // Then
        #expect(sut.backend.performed.map(String.init(describing:)) == ["TapOperator(point: Digit.Point(x: 140.0, y: 220.0))"])
    }
    
    @Test("a slider is moved along its rail from where its value says the thumb is", arguments: [
        snapshotLiteral(role: "slider", value: "50%"),
        snapshotLiteral(role: "slider", value: "50%", track: (0, 0, 0, 0)),
        snapshotLiteral(role: "slider", value: "loud", track: (100, 210, 200, 20)),
        snapshotLiteral(role: "slider", value: "72", track: (100, 210, 200, 20)),
        snapshotLiteral(role: "slider", value: "150%", track: (100, 210, 200, 20))
    ])
    func aSliderNeedsItsRailAndPosition(_ snapshot: String) async throws {
        // Given
        let sut = try DeviceStage()
        
        // When
        let refusal = await #expect(throws: StepFailure.self) {
            _ = try await sut.run(verbCall("move_slider", "{ on: \(snapshot), value: 1 }"))
        }
        
        // Then
        #expect(try #require(refusal).kind == .referenceUnfit)
    }
    
    @Test("a rail with no width or no height is not told as no rail", arguments: [
        (snapshotLiteral(role: "slider", value: "50%"), "no slider rail"),
        (snapshotLiteral(role: "slider", value: "50%", track: (100, 210, 200, 0)), "no width or no height")
    ])
    func aFlatRailIsToldApart(_ snapshot: String, _ expected: String) async throws {
        // Given
        let sut = try DeviceStage()
        
        // When
        let refusal = await #expect(throws: StepFailure.self) {
            _ = try await sut.run(verbCall("move_slider", "{ on: \(snapshot), value: 1 }"))
        }
        
        // Then
        #expect(try #require(refusal).detail.contains(expected))
    }
    
    // MARK: - Public
    // MARK: - Private
}
