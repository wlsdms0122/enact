//
//  InputRecordingDelegate.swift
//  Digit
//
//  Created by JSilver on 11/13/26.
//

import Foundation

/// What a recording session tells, as input events: its delegate methods are called
/// through the Objective-C runtime by name.
final class InputRecordingDelegate: NSObject, @unchecked Sendable {
    // MARK: - Property
    private static let buttonEvent = "XCUIEventType"
    private static let buttons: [String: Button] = ["MenuButtonDown": .home]
    // XCTest's modifier flags, which are not AppKit's.
    private static let modifierFlags: [(Modifier, UInt64)] = [
        (.shift, 1 << 1), (.control, 1 << 2), (.option, 1 << 3), (.command, 1 << 4)
    ]
    // The characters the device makes for the keys press-key names. It makes one for
    // every function key, so which was pressed is not told.
    private static let keyNames: [Character: String] = [
        "\r": "return", "\n": "return", "\u{3}": "return", "\t": "tab", "\u{19}": "tab", "\u{1B}": "escape",
        "\u{8}": "delete", "\u{7F}": "forward-delete", " ": "space",
        "\u{1E}": "up", "\u{1F}": "down", "\u{1C}": "left", "\u{1D}": "right",
        "\u{1}": "home", "\u{4}": "end", "\u{B}": "page-up", "\u{C}": "page-down",
        "\u{10}": InputEvent.Key.function
    ]
    // How the recorder's name of an orientation ends, a longer one before the one it holds.
    private static let orientations: [(String, Orientation)] = [
        ("portraitupsidedown", .portraitUpsideDown), ("portrait", .portrait),
        ("landscapeleft", .landscapeLeft), ("landscaperight", .landscapeRight)
    ]
    
    /// The bundle id of the application the recording was started with.
    private let started: String
    
    // Read and changed on the session's callback queue alone.
    private var sink: (@Sendable (InputEvent) -> Void)?
    private var disconnected: (@Sendable () -> Void)?
    private var hasLeftStarted = false
    
    // MARK: - Initializer
    init(
        started: String,
        sink: @escaping @Sendable (InputEvent) -> Void,
        disconnected: @escaping @Sendable () -> Void
    ) {
        self.started = started
        self.sink = sink
        self.disconnected = disconnected
    }
    
    // MARK: - Public
    /// Tells nothing from here on. Called on the session's callback queue, so an
    /// event being told is told whole before it.
    func end() {
        sink = nil
        disconnected = nil
    }
    
    @objc(recordingSession:didRecordEvent:)
    func recordingSession(_ session: AnyObject, didRecordEvent event: NSObject) {
        let names = event.value(forKey: "eventNames") as? [String] ?? []
        
        // The device tells a button's press and its release as events of their own.
        if let name = names.first, name.hasPrefix(Self.buttonEvent) {
            if let button = Self.buttons[String(name.dropFirst(Self.buttonEvent.count))] { sink?(.button(button)) }
            
            return
        }
        
        let location = event.value(forKey: "startLocation") as? [String: Any]
        let point = location.flatMap { location -> Point? in
            guard let x = (location["x"] as? NSNumber)?.doubleValue, let y = (location["y"] as? NSNumber)?.doubleValue else { return nil }
            
            return x.isFinite && y.isFinite ? Point(x: x, y: y) : nil
        }
        let gesture = InputEvent.Gesture(
            names: names,
            time: Date(timeIntervalSinceReferenceDate: (event.value(forKey: "timestamp") as? NSNumber)?.doubleValue ?? 0),
            duration: (event.value(forKey: "duration") as? NSNumber)?.doubleValue ?? 0,
            point: point,
            element: (event.value(forKey: "startElementSnapshot") as? NSObject).map(Element.init(snapshot:)),
            application: (event.value(forKey: "startApplicationSnapshot") as? NSObject).map(Element.init(snapshot:))
        )
        
        sink?(.gesture(gesture))
    }
    
    /// Keys come as XCTest tells them: the characters made, the ones made without
    /// the modifiers, and the modifier flags.
    @objc(recordingSession:didRecordKeyEvents:)
    func recordingSession(_ session: AnyObject, didRecordKeyEvents keys: NSObject) {
        let characters = keys.value(forKey: "characters") as? String ?? ""
        let unmodified = keys.value(forKey: "charactersIgnoringModfiers") as? String ?? ""
        let flags = (keys.value(forKey: "modifierFlags") as? NSNumber)?.uint64Value ?? 0
        
        sink?(.key(Self.key(characters: characters, unmodified: unmodified, flags: flags)))
    }
    
    /// The daemon tells the application the recording was started with by an empty name:
    /// once as the recording starts, when it is in front already, and each time it comes
    /// back to the front.
    @objc(recordingSession:didRecordApplicationActivated:)
    func recordingSession(_ session: AnyObject, didRecordApplicationActivated bundleID: NSString) {
        if bundleID.length > 0 {
            hasLeftStarted = true
            sink?(.activation(bundleID: bundleID as String))
        } else if hasLeftStarted {
            sink?(.activation(bundleID: started))
        }
    }
    
    @objc(recordingSession:didRecordOrientationChange:)
    func recordingSession(_ session: AnyObject, didRecordOrientationChange orientation: NSString) {
        let name = (orientation as String).lowercased().filter(\.isLetter)
        let known = Self.orientations.first { ending, _ in name.hasSuffix(ending) }
        
        sink?(.orientation(known?.1.rawValue ?? orientation as String))
    }
    
    /// The rest of what a session calls its delegate with, which it calls without
    /// asking whether the delegate answers: where the text goes and where the focus
    /// is are no input.
    @objc(recordingSession:didRecordFirstResponderChangedWithApplicationSnapshot:)
    func recordingSession(_ session: AnyObject, didRecordFirstResponderChangedWithApplicationSnapshot application: AnyObject?) {}
    
    @objc(recordingSession:didRecordNativeFocusItemChangeAtTime:parameterSnapshot:applicationSnapshot:)
    func recordingSession(
        _ session: AnyObject,
        didRecordNativeFocusItemChangeAtTime time: AnyObject?,
        parameterSnapshot: AnyObject?,
        applicationSnapshot: AnyObject?
    ) {}
    
    /// The daemon is gone, with the device or on its own, and tells nothing more.
    @objc(recordingSessionDidDisconnect:)
    func recordingSessionDidDisconnect(_ session: AnyObject) {
        let disconnected = disconnected
        
        end()
        disconnected?()
    }
    
    // MARK: - Private
    /// A character that takes shift to make holds the shift itself, and so does any made
    /// with no modifier but shift; a key press-key names makes none to hold it.
    private static func key(characters: String, unmodified: String, flags: UInt64) -> InputEvent.Key {
        let held = modifierFlags.filter { _, flag in flags & flag != 0 }.map { modifier, _ in modifier }
        let shiftOnly = held.allSatisfy { modifier in modifier == .shift }
        let made = shiftOnly ? characters : unmodified
        
        if made.count == 1, let character = made.first, let name = keyNames[character] {
            return InputEvent.Key(key: name, modifiers: held)
        }
        
        let saysShift = shiftOnly || (KeyboardLayout().press(named: made)?.shifted ?? false)
        
        return InputEvent.Key(key: made, modifiers: held.filter { modifier in modifier != .shift || !saysShift })
    }
}
