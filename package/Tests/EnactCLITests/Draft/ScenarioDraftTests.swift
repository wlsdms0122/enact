//
//  ScenarioDraftTests.swift
//  EnactCLITests
//
//  Created by JSilver on 11/10/26.
//

@testable import Digit
@testable import Enact
import DigitCLI
@testable import EnactCLI
@testable import EnactWarp
import Foundation
import Testing

@Suite("A draft names each press by what the screen showed under it, and waits for the screen it led on to")
struct ScenarioDraftTests {
    // MARK: - Property
    private let screen = try! Screen(width: 400, height: 800)
    
    // MARK: - Initializer
    // MARK: - Test
    @Test("a press on an element the look has waits for it by its label and taps what the wait returns")
    func aPressOnALabelledElementIsCaughtByItsLabel() throws {
        // Given
        let general = observed(label: "General", id: "settings.general", role: .button, y: 400, at: [1])
        var sut = ScenarioDraft(for: URL(fileURLWithPath: "/tmp/settings-walk.yaml"))
        
        // When
        sut.write(.tap(general.snapshot.frame.center), seen: look([general]), hit: hit(general))
        
        // Then
        #expect(sut.text == """
            name: SettingsWalk
            uses: [Enact]
            procedures:
              main:
                access: public
                failing: anything
                body:
                  - let: generalButton
                    value: { call: { procedure: wait_for, arguments: { where: { closure: { parameters: [ { one: Enact.Snapshot } ], result: { of: { ref: one.label }, is: "General" } } } } } }
                  - value: { call: { procedure: tap, arguments: { on: { ref: generalButton } } } }
            
            """)
    }
    
    @Test("an element with no label is caught by its identifier, and one with neither by its role and the text it shows")
    func anUnlabelledElementFallsBack() {
        // Given
        let close = observed(id: "close", role: .button, y: 100, at: [0])
        let search = observed(value: "Search", role: .field, y: 700, at: [1])
        let blank = observed(role: .image, y: 400, at: [2])
        let seen = look([close, search, blank])
        var sut = ScenarioDraft(for: URL(fileURLWithPath: "/tmp/draft.yaml"))
        
        // When
        sut.write(.tap(close.snapshot.frame.center), seen: seen, hit: hit(close))
        sut.write(.tap(search.snapshot.frame.center), seen: seen, hit: hit(search))
        sut.write(.tap(blank.snapshot.frame.center), seen: seen, hit: hit(blank))
        
        // Then
        let text = sut.text
        
        #expect(text.contains("- let: closeButton"))
        #expect(text.contains("result: { of: { ref: one.id }, is: \"close\" }"))
        #expect(text.contains("- let: searchField"))
        #expect(text.contains("{ let: role, type: Enact.Role, value: { case: field } }"))
        #expect(text.contains("is: \"Search\""))
        #expect(text.contains("# element_at finds an element of role image here with nothing to check it by; confirm what is there"))
        #expect(text.contains("{ procedure: tap_point, arguments: { at: { struct: { x: 0.5, y: 0.513 } } } }"))
    }
    
    @Test("a press on what no look names checks element_at's label, and a press on nothing asks to confirm")
    func aPressOutsideTheLookIsAPoint() {
        // Given
        let pill = observed(label: "Pill", role: .button, y: 400, at: [])
        let root = Snapshot(
            Element(label: "App", role: .container, frame: Element.Frame(x: 0, y: 0, width: 400, height: 800)),
            at: []
        )
        let seen = look([observed(label: "Title", role: .heading, y: 100, at: [0])])
        var sut = ScenarioDraft(for: URL(fileURLWithPath: "/tmp/draft.yaml"))
        
        // When
        sut.write(.tap(Point(x: 200, y: 420)), seen: seen, hit: pill)
        sut.write(.tap(Point(x: 200, y: 20)), seen: seen, hit: ObservedElement(root, text: "App"))
        sut.write(.tap(Point(x: 200, y: 600)), seen: seen, hit: nil)
        
        // Then
        #expect(body(of: sut) == [
            "# no look names what is pressed here, so element_at checks it",
            "- value: { call: { procedure: repeat, arguments: { timeout: 10.0, debounce: 0.5, body: { closure: { returns: \"Enact.Snapshot?\", result: { call: { procedure: element_at, arguments: { at: { struct: { x: 0.5, y: 0.525 } } } } } } }, until: { closure: { parameters: [ { hit: \"Enact.Snapshot?\" } ], result: { of: { ref: \"hit?.label\" }, is: \"Pill\" } } } } } }",
            "- value: { call: { procedure: tap_point, arguments: { at: { struct: { x: 0.5, y: 0.525 } } } } }",
            "# nothing answers a press here; confirm what is there",
            "- value: { call: { procedure: tap_point, arguments: { at: { struct: { x: 0.5, y: 0.025 } } } } }",
            "# nothing answers a press here; confirm what is there",
            "- value: { call: { procedure: tap_point, arguments: { at: { struct: { x: 0.5, y: 0.75 } } } } }"
        ])
    }
    
    @Test("a catch more than one element answers to says which one was pressed and what it is inside")
    func aSharedCatchIsCommented() {
        // Given
        let first = observed(label: "Edit", role: .button, y: 100, at: [0])
        let list = observed(id: "list", role: .container, y: 500, at: [1])
        let second = observed(label: "Edit", role: .button, y: 500, at: [1, 0])
        var sut = ScenarioDraft(for: URL(fileURLWithPath: "/tmp/draft.yaml"))
        
        // When
        sut.write(.tap(second.snapshot.frame.center), seen: look([first, list, second]), hit: hit(second))
        sut.write(.tap(first.snapshot.frame.center), seen: look([first, list, second]), hit: hit(first))
        
        // Then
        let lines = body(of: sut)
        
        #expect(lines[0] == "# this catches 2 elements; the one pressed is the 2nd in reading order, inside #list")
        #expect(lines[1] == "- let: editButton")
        #expect(lines[4] == "# this catches 2 elements; the one pressed is the 1st in reading order")
        #expect(lines[5] == "- let: editButton2")
    }
    
    @Test("text that would end its line is escaped wherever a draft writes it, in a comment as in a string, and the draft still builds", arguments: [
        ("\n", "\\n"), ("\r", "\\u000D"), ("\u{85}", "\\u0085"), ("\u{2028}", "\\u2028"), ("\u{2029}", "\\u2029"),
        ("\u{0}", "\\u0000"), ("\u{9B}", "\\u009B")
    ])
    func whatEndsALineIsEscaped(_ broken: String, _ escaped: String) async throws {
        // Given
        let first = observed(label: "Edit", role: .button, y: 100, at: [0])
        let account = observed(label: "Account\(broken)Balance", role: .container, y: 500, at: [1])
        let second = observed(label: "Edit", role: .button, y: 500, at: [1, 0])
        let note = observed(label: "Read\(broken)me", role: .button, y: 300, at: [2])
        let seen = look([first, account, second, note])
        var sut = ScenarioDraft(for: URL(fileURLWithPath: "/tmp/draft.yaml"))
        
        // When
        sut.write(.tap(second.snapshot.frame.center), seen: seen, hit: hit(second))
        sut.write(.tap(note.snapshot.frame.center), seen: seen, hit: hit(note))
        sut.write(.comment("no verb does this: touch\(broken)--phase down"), seen: nil, hit: nil)
        
        // Then
        let lines = body(of: sut)
        
        #expect(lines.first == "# this catches 2 elements; the one pressed is the 2nd in reading order, inside \"Account\(escaped)Balance\"")
        #expect(lines.contains { line in line.contains("is: \"Read\(escaped)me\"") })
        #expect(lines.last == "# no verb does this: touch\(escaped)--phase down")
        
        _ = try await Engine().check(.source(ScenarioSource(file: "-", text: sut.text)), store: SearchPathStore(roots: []))
    }
    
    @Test("a label more than one element shows gives way to the identifier when that catches the pressed one alone")
    func aSharedLabelGivesWayToAnIdentifier() {
        // Given
        let root = observed(label: "Settings", role: .container, y: 300, at: [0])
        let back = observed(label: "Settings", id: "BackButton", role: .button, y: 80, at: [0, 0])
        var sut = ScenarioDraft(for: URL(fileURLWithPath: "/tmp/draft.yaml"))
        
        // When
        sut.write(.tap(back.snapshot.frame.center), seen: look([root, back]), hit: hit(back))
        
        // Then
        let lines = body(of: sut)
        
        #expect(lines[0] == "- let: backbuttonButton")
        #expect(lines[1].contains(#"{ of: { ref: one.id }, is: "BackButton" }"#))
    }
    
    @Test("where no catch holds of the pressed element alone, the first under which it is the first in reading order is used")
    func aCatchThatFindsThePressedOneFirstIsUsed() {
        // Given
        let note = observed(label: "Delete", role: .text, y: 100, at: [0])
        let pressed = observed(label: "Delete", role: .button, y: 300, at: [1])
        let other = observed(label: "Delete", role: .button, y: 500, at: [2])
        var sut = ScenarioDraft(for: URL(fileURLWithPath: "/tmp/draft.yaml"))
        
        // When
        sut.write(.tap(pressed.snapshot.frame.center), seen: look([note, pressed, other]), hit: hit(pressed))
        
        // Then
        let lines = body(of: sut)
        
        #expect(lines[0] == "# this catches 2 elements; the one pressed is the 1st in reading order")
        #expect(lines[1] == "- let: deleteButton")
        #expect(lines[2].contains("{ let: role, type: Enact.Role, value: { case: button } }"))
        #expect(lines[2].contains("is: \"Delete\""))
        #expect(!lines[2].contains("ref: one.label"))
    }
    
    @Test("the screen a press led on to is waited for by what it newly shows, a heading first, then a field or a button, then a text")
    func theNextScreenIsWaitedForByTier() {
        // Given
        let row = observed(label: "General", role: .button, y: 400, at: [0])
        let heading = observed(label: "General", role: .heading, y: 100, at: [0])
        let about = observed(label: "About", role: .button, y: 300, at: [1])
        let note = observed(label: "Manage your setup", role: .text, y: 200, at: [2])
        let before = look([row])
        
        // When
        let walk = [
            look([heading, about, note]),
            look([row, about, note]),
            look([row, note]),
            look([row])
        ].map { after in
            var sut = ScenarioDraft(for: URL(fileURLWithPath: "/tmp/draft.yaml"))
            
            sut.waitForScreen(before: before, after: after)
            
            return body(of: sut)
        }
        
        // Then
        #expect(walk[0][0].contains("value: { case: heading }") && walk[0][0].contains("is: \"General\""))
        #expect(walk[1][0].contains("value: { case: button }") && walk[1][0].contains("is: \"About\""))
        #expect(walk[2][0].contains("value: { case: text }") && walk[2][0].contains("is: \"Manage your setup\""))
        #expect(walk[3] == ["# the screen after this showed nothing new to wait for"])
    }
    
    @Test("within a tier the text the screen shows once wins, then the first in reading order")
    func aTieGoesToWhatIsShownOnce() {
        // Given
        let before = look([observed(label: "Back", role: .button, y: 50, at: [0])])
        let repeated = observed(label: "Wi-Fi", role: .heading, y: 100, at: [0])
        let echo = observed(label: "Wi-Fi", role: .text, y: 300, at: [1])
        let once = observed(label: "Networks", role: .heading, y: 200, at: [2])
        let later = observed(label: "Other", role: .heading, y: 400, at: [3])
        
        // When
        let picked = [look([repeated, echo, once, later]), look([once, later])].map { after in
            var sut = ScenarioDraft(for: URL(fileURLWithPath: "/tmp/draft.yaml"))
            
            sut.waitForScreen(before: before, after: after)
            
            return body(of: sut)[0]
        }
        
        // Then
        #expect(picked[0].contains("is: \"Networks\""))
        #expect(picked[1].contains("is: \"Networks\""))
    }
    
    @Test("the keyboard and the row of predicted words above it are never what a screen is waited for by")
    func theKeyboardIsLeftOut() {
        // Given
        let field = observed(value: "Search", role: .field, y: 100, at: [0])
        let typed = observed(value: "wi", role: .field, y: 100, at: [0])
        let predicted = observed(label: "With", role: .button, y: 570, at: [1])
        let key = observed(label: "q", role: .key, y: 590, at: [2])
        let hint = observed(label: "No results", role: .text, y: 300, at: [3])
        
        // When
        let drafts = [look([typed, predicted, key]), look([typed, predicted, key, hint])].map { after in
            var sut = ScenarioDraft(for: URL(fileURLWithPath: "/tmp/draft.yaml"))
            
            sut.waitForScreen(before: look([field]), after: after)
            
            return body(of: sut)[0]
        }
        
        // Then
        #expect(drafts[0].contains("value: { case: field }") && drafts[0].contains("is: \"wi\""))
        #expect(drafts[1].contains("value: { case: field }"))
        #expect(!drafts.contains { line in line.contains("With") || line.contains("{ case: key }") })
    }
    
    @Test("a key with no width or height does not say where the keyboard starts")
    func anUnplacedKeyHidesNothing() {
        // Given
        let unplaced = ObservedElement(
            Snapshot(Element(label: "w", role: .key, frame: Element.Frame(x: 0, y: 0, width: 0, height: 0)), at: [0]),
            text: "w"
        )
        let hint = observed(label: "No results", role: .text, y: 300, at: [1])
        let key = observed(label: "q", role: .key, y: 590, at: [2])
        var sut = ScenarioDraft(for: URL(fileURLWithPath: "/tmp/draft.yaml"))
        
        // When
        sut.waitForScreen(before: look([]), after: look([unplaced, hint, key]))
        
        // Then
        #expect(body(of: sut)[0].contains("is: \"No results\""))
    }
    
    @Test("a press that may lead on to another screen leaves a wait the next look settles, before what comes after it")
    func aPressLeavesAWaitTheNextLookSettles() {
        // Given
        let general = observed(label: "General", role: .button, y: 400, at: [0])
        let heading = observed(label: "General", role: .heading, y: 100, at: [0])
        let typing = DraftOperation.call(.call("type_text", [DraftNode.Entry("text", .quoted("wifi"))]))
        var sut = ScenarioDraft(for: URL(fileURLWithPath: "/tmp/draft.yaml"))
        
        // When
        sut.write(.tap(general.snapshot.frame.center), seen: look([general]), hit: hit(general))
        
        let opened = sut.awaitsScreen
        
        sut.settle(on: look([heading]))
        
        let settled = sut.awaitsScreen
        
        sut.write(typing, seen: nil, hit: nil)
        
        // Then
        let lines = body(of: sut)
        
        #expect(opened)
        #expect(!settled)
        #expect(!sut.awaitsScreen)
        #expect(lines.count == 5)
        #expect(lines[0] == "- let: generalButton")
        #expect(lines[2].contains("procedure: tap,"))
        #expect(lines[3].contains("value: { case: heading }") && lines[3].contains("is: \"General\""))
        #expect(lines[4].contains("procedure: type_text"))
    }
    
    @Test("an open wait is settled by the look before a line even where that line then fails, so nothing is left to settle at the end")
    func aWaitIsSettledBeforeAFailedLine() {
        // Given
        let general = observed(label: "General", role: .button, y: 400, at: [0])
        let heading = observed(label: "General", role: .heading, y: 100, at: [0])
        var sut = ScenarioDraft(for: URL(fileURLWithPath: "/tmp/draft.yaml"))
        
        sut.write(.tap(general.snapshot.frame.center), seen: look([general]), hit: hit(general))
        
        // When
        // The look before the next line settles the wait, and the line fails,
        // so nothing is written for it.
        sut.settle(on: look([heading]))
        
        let written = body(of: sut)
        
        // The end of input finds no wait open.
        sut.settle(on: look([general]))
        
        // Then
        #expect(!sut.awaitsScreen)
        #expect(written.count == 4)
        #expect(written[3].contains("value: { case: heading }"))
        #expect(body(of: sut) == written)
    }
    
    @Test("a wait left unsettled is closed with a comment, and nothing is written where none is open")
    func aWaitLeftUnsettled() {
        // Given
        let general = observed(label: "General", role: .button, y: 400, at: [0])
        let seen = look([general])
        var sut = ScenarioDraft(for: URL(fileURLWithPath: "/tmp/draft.yaml"))
        
        // When
        sut.leaveUnsettled()
        
        let untouched = body(of: sut)
        
        sut.write(.tap(general.snapshot.frame.center), seen: seen, hit: hit(general))
        sut.leaveUnsettled()
        sut.settle(on: seen)
        
        // Then
        #expect(untouched.isEmpty)
        #expect(!sut.awaitsScreen)
        #expect(body(of: sut).last == "# the next input came before the screen after this was read; wait here for what it showed")
    }
    
    @Test("a wait is settled at the end of input, with a comment where that look failed, and what leads on nowhere opens none")
    func aWaitIsSettledAtTheEnd() {
        // Given
        let general = observed(label: "General", role: .button, y: 400, at: [0])
        let seen = look([general])
        var sut = ScenarioDraft(for: URL(fileURLWithPath: "/tmp/draft.yaml"))
        
        // When
        sut.write(.call(.call("type_text", [DraftNode.Entry("text", .quoted("wifi"))])), seen: seen, hit: nil)
        
        let afterTyping = sut.awaitsScreen
        
        sut.write(.tap(general.snapshot.frame.center), seen: seen, hit: hit(general))
        sut.settle(on: nil)
        
        // Then
        let lines = body(of: sut)
        
        #expect(!afterTyping)
        #expect(!sut.awaitsScreen)
        #expect(lines.last == "# the screen after this showed nothing new to wait for")
        #expect(lines.filter { line in line.hasPrefix("#") }.count == 1)
    }
    
    @Test("nothing is waited for after a press that is written as a comment, named or not")
    func aCommentedPressLeadsNowhere() {
        // Given
        let general = observed(label: "General", role: .button, y: 400, at: [0])
        let seen = look([general])
        let away = Point(x: 10, y: 10)
        let past = Point(x: general.snapshot.frame.center.x, y: 5_000)
        let presses: [(DraftOperation, ObservedScreen?, ObservedElement?)] = [
            (.longPress(away, duration: 1), seen, nil),
            (.performAction(away, action: "Archive"), seen, nil),
            (.moveSlider(general.snapshot.frame, to: 0.5), seen, nil),
            (.tap(away), nil, nil),
            (.gesture(past, [.move(to: Point(x: past.x, y: 6_000), duration: 1)]), seen, hit(general))
        ]
        
        for (press, seen, hit) in presses {
            var sut = ScenarioDraft(for: URL(fileURLWithPath: "/tmp/draft.yaml"))
            
            // When
            sut.write(press, seen: seen, hit: hit)
            
            let written = body(of: sut)
            let isOpen = sut.awaitsScreen
            
            sut.settle(on: look([observed(label: "Next", role: .heading, y: 100, at: [0])]))
            
            // Then
            #expect(written.last?.hasPrefix("#") == true)
            #expect(!isOpen)
            #expect(body(of: sut) == written)
        }
    }
    
    @Test("an action is done by what a wait catches, and what it brought up is waited for")
    func anActionIsDoneByWhatOffersIt() throws {
        // Given
        let mail = observed(label: "Mail", role: .button, y: 200, at: [0])
        let undo = observed(label: "Undo", role: .button, y: 700, at: [1])
        let line = #"perform-action --point 100,200 'Move to "A"'"#
        let command = try #require(try SessionInterpreter(udid: "probe").command(Data(line.utf8)))
        let operation = try #require(try DraftOperation(command, line: line))
        var sut = ScenarioDraft(for: URL(fileURLWithPath: "/tmp/draft.yaml"))
        
        // When
        sut.write(operation, seen: look([mail]), hit: hit(mail))
        
        let opened = sut.awaitsScreen
        
        sut.settle(on: look([mail, undo]))
        
        // Then
        let lines = body(of: sut)
        
        #expect(operation.point == Point(x: 100, y: 200))
        #expect(opened)
        #expect(lines.count == 4)
        #expect(lines[2].contains("procedure: perform_action,") && lines[2].contains(#"action: "Move to \"A\"""#))
        #expect(lines.last?.contains("is: \"Undo\"") == true)
    }
    
    @Test("what a slider moved brought up is waited for")
    func whatASliderBroughtUpIsWaitedFor() {
        // Given
        let slider = observed(label: "Brightness", role: .slider, y: 600, at: [0])
        let apply = observed(label: "Apply", role: .button, y: 700, at: [1])
        var sut = ScenarioDraft(for: URL(fileURLWithPath: "/tmp/draft.yaml"))
        
        // When
        sut.write(.moveSlider(slider.snapshot.frame, to: 0.5), seen: look([slider]), hit: hit(slider))
        
        let opened = sut.awaitsScreen
        
        sut.settle(on: look([slider, apply]))
        
        // Then
        let lines = body(of: sut)
        
        #expect(opened)
        #expect(lines.count == 4)
        #expect(lines[2].contains("procedure: move_slider,"))
        #expect(lines.last?.contains("is: \"Apply\"") == true)
    }
    
    @Test("a draft of a walk builds as a scenario")
    func aDraftBuilds() async throws {
        // Given
        let general = observed(label: "General", role: .button, y: 400, at: [0])
        let search = observed(value: "Search", role: .field, y: 700, at: [1])
        let heading = observed(label: "General", role: .heading, y: 100, at: [0])
        var sut = ScenarioDraft(for: URL(fileURLWithPath: "/tmp/settings-walk.yaml"))
        
        sut.write(.call(.call("launch_app", [DraftNode.Entry("bundle_id", .quoted("com.apple.Preferences"))])), seen: nil, hit: nil)
        sut.write(.tap(general.snapshot.frame.center), seen: look([general, search]), hit: hit(general))
        sut.settle(on: look([heading]))
        sut.write(.tap(search.snapshot.frame.center), seen: look([general, search]), hit: hit(search))
        sut.settle(on: look([general]))
        sut.write(.tap(Point(x: 10, y: 10)), seen: look([general]), hit: nil)
        sut.settle(on: look([heading]))
        sut.write(.tap(Point(x: 200, y: 420)), seen: look([heading]), hit: hit(general))
        sut.settle(on: nil)
        sut.write(.call(.call("type_text", [DraftNode.Entry("text", .quoted("wifi \"5G\""))])), seen: nil, hit: nil)
        sut.write(.comment("no verb does this: set-orientation landscape-left"), seen: nil, hit: nil)
        sut.write(.swipe(general.snapshot.frame.center, direction: .up, duration: 0.3), seen: look([general]), hit: hit(general))
        sut.settle(on: nil)
        var input = RecordedInput()
        
        for operation in [.key(InputEvent.Key(key: "c", modifiers: [.command])), .button(.home)].flatMap({ event in input.written(event, keys: []) }) {
            sut.write(operation, seen: nil, hit: nil)
        }
        
        // When
        let scenario = try await Engine().check(
            .source(ScenarioSource(file: "-", text: sut.text)),
            store: SearchPathStore(roots: [])
        )
        
        // Then
        #expect(scenario.entry != nil)
    }
    
    @Test("a draft builds under the name its file gives, and as Draft where that is no name a scenario is found under", arguments: [
        ("enact", "Draft"), ("native", "Draft"), ("standard", "Draft"), ("2-taps", "Draft"), ("열기", "Draft"),
        ("enact-walk", "EnactWalk"), ("string", "String"), ("self", "Self"), ("null", "Null"), ("true", "True")
    ])
    func aDraftIsFoundUnderItsName(_ file: String, _ name: String) async throws {
        // Given
        var sut = ScenarioDraft(for: URL(fileURLWithPath: "/tmp/\(file).yaml"))
        
        // When
        sut.write(.call(.call("press_button", [DraftNode.Entry("button", .enumCase("home"))])), seen: nil, hit: nil)
        
        let root = ScenarioRoot.source(ScenarioSource(file: "/tmp/\(file).yaml", text: sut.text))
        
        // Then
        #expect(root.name == name)
        #expect(try await Engine().check(root, store: SearchPathStore(roots: [])).entry != nil)
    }
    
    @Test("a recorded swipe waits for what it began on and swipes on from where it began, the way it went")
    func aRecordedSwipe() {
        // Given
        let general = observed(label: "General", role: .button, y: 400, at: [0])
        var sut = ScenarioDraft(for: URL(fileURLWithPath: "/tmp/draft.yaml"))
        
        // When
        sut.write(.swipe(general.snapshot.frame.center, direction: .up, duration: 0.3), seen: look([general]), hit: hit(general))
        
        // Then
        let lines = body(of: sut)
        
        #expect(sut.awaitsScreen)
        #expect(lines.last == "- value: { call: { procedure: swipe_between, arguments: { from: { struct: { x: 0.5, y: 0.513 } }, to: { struct: { x: 0.5, y: 0.0 } }, duration: 0.3 } } }")
        #expect(lines.first?.contains(#"is: "General""#) == true)
    }
    
    @Test("a stroke is cut at the edges of the screen, and one that stays past an edge is a comment", arguments: [
        (
            ((200, 810), (200, 400)),
            "- value: { call: { procedure: swipe_between, arguments: { from: { struct: { x: 0.5, y: 1.0 } }, to: { struct: { x: 0.5, y: 0.5 } }, duration: 0.2 } } }"
        ),
        (
            ((-8, 400), (440, 400)),
            "- value: { call: { procedure: swipe_between, arguments: { from: { struct: { x: 0.0, y: 0.5 } }, to: { struct: { x: 1.0, y: 0.5 } }, duration: 0.2 } } }"
        ),
        (
            ((200, 810), (200, 860)),
            "# the screen shows nothing of this stroke to draw: swipe_between at { struct: { x: 0.5, y: 1.0 } }"
        )
    ] as [(((Double, Double), (Double, Double)), String)])
    func aStrokeIsCutAtTheEdges(_ ends: ((Double, Double), (Double, Double)), _ written: String) throws {
        // Given
        let (start, end) = (Point(x: ends.0.0, y: ends.0.1), Point(x: ends.1.0, y: ends.1.1))
        var sut = ScenarioDraft(for: URL(fileURLWithPath: "/tmp/draft.yaml"))
        
        // When
        sut.write(.stroke(verb: "swipe_between", try Stroke(start: start, end: end, duration: 0.2)), seen: look([]), hit: nil)
        
        // Then
        #expect(body(of: sut) == [written])
    }
    
    @Test("a recorded swipe and each finger of a two-finger drag that begin past an edge begin at it")
    func whatBeginsPastAnEdgeBeginsAtIt() {
        // Given
        let first = FingerPath(start: Point(x: 100, y: 804), end: Point(x: 100, y: 400))
        let second = FingerPath(start: Point(x: 300, y: 804), end: Point(x: 300, y: 400))
        var sut = ScenarioDraft(for: URL(fileURLWithPath: "/tmp/draft.yaml"))
        
        // When
        sut.write(.swipe(Point(x: 200, y: 804), direction: .up, duration: 0.3), seen: look([]), hit: nil)
        sut.write(.twoFingerDrag(first, second, duration: 0.5), seen: look([]), hit: nil)
        
        // Then
        #expect(body(of: sut) == [
            "- value: { call: { procedure: swipe_between, arguments: { from: { struct: { x: 0.5, y: 1.0 } }, to: { struct: { x: 0.5, y: 0.4 } }, duration: 0.3 } } }",
            "- value: { call: { procedure: two_finger_drag, arguments: { first: { struct: { from: { struct: { x: 0.25, y: 1.0 } }, to: { struct: { x: 0.25, y: 0.5 } } } }, second: { struct: { from: { struct: { x: 0.75, y: 1.0 } }, to: { struct: { x: 0.75, y: 0.5 } } } }, duration: 0.5 } } }"
        ])
    }
    
    @Test("a gesture is written step by step, and a point past an edge at it")
    func aGestureIsWrittenStepByStep() {
        // Given
        let steps: [GestureStep] = [
            .rest(duration: 0.6),
            .move(to: Point(x: 100, y: 804), duration: 0.5)
        ]
        var sut = ScenarioDraft(for: URL(fileURLWithPath: "/tmp/draft.yaml"))
        
        // When
        sut.write(.gesture(Point(x: 100, y: 400), steps), seen: look([]), hit: nil)
        
        // Then
        #expect(body(of: sut) == [
            "- value: { call: { procedure: gesture, arguments: { from: { struct: { x: 0.25, y: 0.5 } }, steps: [ { case: { rest: { duration: 0.6 } } }, { case: { move: { to: { struct: { x: 0.25, y: 1.0 } }, duration: 0.5 } } } ] } } }"
        ])
    }
    
    @Test("a gesture that moves only past an edge is a comment, and one that never moves is written")
    func aGestureTheEdgesLeaveNothingOf() {
        // Given
        let past = Point(x: 200, y: 810)
        let still = Point(x: 200, y: 400)
        var sut = ScenarioDraft(for: URL(fileURLWithPath: "/tmp/draft.yaml"))
        
        // When
        sut.write(.gesture(past, [.move(to: Point(x: 200, y: 860), duration: 0.5)]), seen: look([]), hit: nil)
        sut.write(.gesture(still, [.rest(duration: 0.5)]), seen: look([]), hit: nil)
        
        // Then
        #expect(body(of: sut) == [
            "# the screen shows nothing of this gesture to draw: gesture at { struct: { x: 0.5, y: 1.0 } }",
            "- value: { call: { procedure: gesture, arguments: { from: { struct: { x: 0.5, y: 0.5 } }, steps: [ { case: { rest: { duration: 0.5 } } } ] } } }"
        ])
    }
    
    @Test("a two-finger drag the edges leave with no finger moving, or both at one point, is a comment, and one finger may stay", arguments: [
        (
            ((100, 810), (100, 860)), ((300, 810), (300, 860)),
            "# the screen shows no two strokes of this to draw: two_finger_drag from { struct: { x: 0.25, y: 1.0 } } to { struct: { x: 0.25, y: 1.0 } } and from { struct: { x: 0.75, y: 1.0 } } to { struct: { x: 0.75, y: 1.0 } }"
        ),
        (
            ((100, 804), (100, 400)), ((100, 830), (300, 400)),
            "# the screen shows no two strokes of this to draw: two_finger_drag from { struct: { x: 0.25, y: 1.0 } } to { struct: { x: 0.25, y: 0.5 } } and from { struct: { x: 0.25, y: 1.0 } } to { struct: { x: 0.75, y: 0.5 } }"
        ),
        (
            ((100, 400), (100, 804)), ((300, 400), (100, 830)),
            "# the screen shows no two strokes of this to draw: two_finger_drag from { struct: { x: 0.25, y: 0.5 } } to { struct: { x: 0.25, y: 1.0 } } and from { struct: { x: 0.75, y: 0.5 } } to { struct: { x: 0.25, y: 1.0 } }"
        ),
        (
            ((100, 810), (100, 860)), ((300, 810), (300, 400)),
            "- value: { call: { procedure: two_finger_drag, arguments: { first: { struct: { from: { struct: { x: 0.25, y: 1.0 } }, to: { struct: { x: 0.25, y: 1.0 } } } }, second: { struct: { from: { struct: { x: 0.75, y: 1.0 } }, to: { struct: { x: 0.75, y: 0.5 } } } }, duration: 0.5 } } }"
        )
    ] as [(((Double, Double), (Double, Double)), ((Double, Double), (Double, Double)), String)])
    func aTwoFingerDragTheEdgesLeaveNothingOf(
        _ one: ((Double, Double), (Double, Double)),
        _ other: ((Double, Double), (Double, Double)),
        _ written: String
    ) {
        // Given
        let first = FingerPath(start: Point(x: one.0.0, y: one.0.1), end: Point(x: one.1.0, y: one.1.1))
        let second = FingerPath(start: Point(x: other.0.0, y: other.0.1), end: Point(x: other.1.0, y: other.1.1))
        var sut = ScenarioDraft(for: URL(fileURLWithPath: "/tmp/draft.yaml"))
        
        // When
        sut.write(.twoFingerDrag(first, second, duration: 0.5), seen: look([]), hit: nil)
        
        // Then
        #expect(body(of: sut) == [written])
    }
    
    @Test("a recorded swipe no look read the screen for is a comment")
    func aRecordedSwipeUnseen() {
        // Given
        var sut = ScenarioDraft(for: URL(fileURLWithPath: "/tmp/draft.yaml"))
        
        // When
        sut.write(.swipe(Point(x: 200, y: 410), direction: .left, duration: 0.3), seen: nil, hit: nil)
        
        // Then
        #expect(body(of: sut) == ["# no look read the screen to give the swipe as fractions of: swipe left from 200.0,410.0"])
    }
    
    // MARK: - Public
    // MARK: - Private
    private func observed(
        label: String? = nil,
        id: String? = nil,
        value: String? = nil,
        role: Role,
        y: Double,
        at indexPath: [Int]
    ) -> ObservedElement {
        let snapshot = Snapshot(
            Element(id: id, label: label, value: value, role: role, frame: Element.Frame(x: 100, y: y, width: 200, height: 20)),
            at: indexPath
        )
        let text = [.field, .secureField].contains(role) ? value ?? "" : label ?? ""
        
        return ObservedElement(snapshot, text: text)
    }
    
    /// What element_at reads of an element of a look: the same, standing in
    /// no look.
    private func hit(_ element: ObservedElement) -> ObservedElement {
        ObservedElement(
            Snapshot(
                id: element.snapshot.id,
                label: element.snapshot.label,
                value: element.snapshot.value,
                role: element.snapshot.role,
                enabled: element.snapshot.enabled,
                actions: element.snapshot.actions,
                frame: element.snapshot.frame,
                track: element.snapshot.track,
                indexPath: []
            ),
            text: element.text
        )
    }
    
    private func look(_ elements: [ObservedElement]) -> ObservedScreen {
        ObservedScreen(screen, elements: elements)
    }
    
    /// The lines of the draft's main body and the comments in it.
    private func body(of draft: ScenarioDraft) -> [String] {
        draft.text
            .split(separator: "\n")
            .drop { line in line != "    failing: anything" }
            .dropFirst()
            .filter { line in !line.hasPrefix("    body:") }
            .map { line in line.trimmingCharacters(in: .whitespaces) }
    }
}
