//
//  EnactVocabulary.swift
//  EnactWarp
//
//  Created by JSilver on 10/31/26.
//

import Digit
import Foundation
import Warp
import WarpStandard
import WarpSyntax
import WarpYAML

/// What Enact lends a scenario: the library document the binary carries,
/// written in the YAML notation over the native verbs, the natives, and the
/// standard vocabulary, with the front end a scenario written over them is
/// read with.
package struct EnactVocabulary: Sendable {
    // MARK: - Property
    // The structs a look returns and a verb takes.
    package static let screenType: Warp.Name = "Enact.Screen"
    static let snapshotType: Warp.Name = "Enact.Snapshot"
    static let frameType: Warp.Name = "Enact.Frame"
    static let pointType: Warp.Name = "Enact.Point"
    static let windowType: Warp.Name = "Enact.Window"
    static let menuItemType: Warp.Name = "Enact.MenuItem"
    
    // The words a verb takes, each set an enum of its own.
    package static let role = WordSet<Role>("Enact.Role")
    package static let direction = WordSet<Direction>("Enact.Direction")
    package static let button = WordSet<Button>("Enact.Button")
    package static let modifier = WordSet<Modifier>("Enact.Modifier")
    static let pointerButton = WordSet<PointerButton>("Enact.PointerButton")
    package static let biometricOutcome = WordSet<BiometricOutcome>("Enact.BiometricOutcome")
    package static let appearance = WordSet<Appearance>("Enact.Appearance")
    package static let contentSize = WordSet<ContentSize>("Enact.ContentSize")
    package static let contrast = WordSet<Contrast>("Enact.Contrast")
    package static let orientation = WordSet<Orientation>("Enact.Orientation")
    package static let privacyDecision = WordSet<SetPrivacyOperator.Decision>("Enact.PrivacyDecision")
    package static let privacyService = WordSet<PrivacyService>("Enact.PrivacyService")
    package static let dataNetwork = WordSet<DataNetwork>("Enact.DataNetwork")
    package static let wifiMode = WordSet<WifiMode>("Enact.WifiMode")
    package static let cellularMode = WordSet<CellularMode>("Enact.CellularMode")
    package static let batteryState = WordSet<BatteryState>("Enact.BatteryState")
    static let appState = WordSet<AppState>("Enact.AppState")
    
    // The modules the front end is handed beside the scenarios, whose names no
    // scenario is the module of.
    package static let modules: Set<String> = ["Enact", "Native", "Standard"]
    
    // The declarations of what the natives module brings, which the front end
    // reads apart from it: its types, part of the module `Enact` a scenario
    // uses, and its natives, the module `Native` only the library uses, since
    // each is named as the verb that calls it.
    private static let typeDeclarations = Dependency.interface(Data(Library.types.utf8), module: "Enact")
    private static let nativeDeclarations = Dependency.interface(Data(Library.natives.utf8), module: "Native")
    
    // Every standard bundle but running at once: a scenario drives one device.
    private static let standard = Module.sharedGround
        + Module.logic
        + Module.math
        + Module.text
        + Module.collection
        + Module.optional
        + Module.control
    
    // The natives that drive the device, by the verb each serves.
    private static let deviceActions: [String: any EnactAction.Type] = [
        "tap": TapAction.self,
        "tap_point": TapPointAction.self,
        "long_press": LongPressAction.self,
        "type_text": TypeTextAction.self,
        "move_slider": MoveSliderAction.self,
        "press_key": PressKeyAction.self,
        "press_button": PressButtonAction.self,
        "long_press_button": LongPressButtonAction.self,
        "swipe": SwipeAction.self,
        "swipe_between": SwipeBetweenAction.self,
        "swipe_on": SwipeOnAction.self,
        "drag": DragAction.self,
        "drag_on": DragOnAction.self,
        "drag_toward": DragTowardAction.self,
        "drag_path": DragPathAction.self,
        "two_finger_drag": TwoFingerDragAction.self,
        "gesture": GestureAction.self,
        "pinch": PinchAction.self,
        "respond_biometric": RespondBiometricAction.self,
        "launch_app": LaunchAppAction.self,
        "activate_app": ActivateAppAction.self,
        "terminate_app": TerminateAppAction.self,
        "app_state": AppStateAction.self,
        "uninstall_app": UninstallAppAction.self,
        "install_app": InstallAppAction.self,
        "open_url": OpenURLAction.self,
        "push_notification": PushNotificationAction.self,
        "set_appearance": SetAppearanceAction.self,
        "set_content_size": SetContentSizeAction.self,
        "set_contrast": SetContrastAction.self,
        "set_privacy": SetPrivacyAction.self,
        "reset_privacy": ResetPrivacyAction.self,
        "set_location": SetLocationAction.self,
        "set_location_route": SetLocationRouteAction.self,
        "set_location_waypoints": SetLocationWaypointsAction.self,
        "clear_location": ClearLocationAction.self,
        "set_status_bar": SetStatusBarAction.self,
        "clear_status_bar": ClearStatusBarAction.self,
        "set_orientation": SetOrientationAction.self,
        "fold": FoldAction.self,
        "unfold": UnfoldAction.self,
        "set_hinge_angle": SetHingeAngleAction.self,
        "hinge_angle": HingeAngleAction.self,
        "connect_hardware_keyboard": ConnectHardwareKeyboardAction.self,
        "disconnect_hardware_keyboard": DisconnectHardwareKeyboardAction.self,
        "set_keyboard_language": SetKeyboardLanguageAction.self,
        "is_app_accessibility_enabled": IsAppAccessibilityEnabledAction.self,
        "enable_app_accessibility": EnableAppAccessibilityAction.self,
        "disable_app_accessibility": DisableAppAccessibilityAction.self,
        "add_media": AddMediaAction.self,
        "add_certificate": AddCertificateAction.self,
        "add_root_certificate": AddRootCertificateAction.self,
        "reset_keychain": ResetKeychainAction.self,
        "screenshot": ScreenshotAction.self,
        "set_pasteboard": SetPasteboardAction.self,
        "read_pasteboard": ReadPasteboardAction.self,
        "look": LookAction.self,
        "element_at": ElementAtAction.self,
        "windows": WindowsAction.self,
        "look_at": LookAtAction.self,
        "element_in": ElementInAction.self,
        "click": ClickAction.self,
        "double_click": DoubleClickAction.self,
        "right_click": RightClickAction.self,
        "drag_pointer": DragPointerAction.self,
        "pointer_gesture": PointerGestureAction.self,
        "scroll_by": ScrollByAction.self,
        "press_key_in": PressKeyInAction.self,
        "insert_text": InsertTextAction.self,
        "perform_action": PerformActionAction.self,
        "menu_items": MenuItemsAction.self,
        "choose_menu": ChooseMenuAction.self,
        "screenshot_of": ScreenshotOfAction.self,
        "record": RecordAction.self,
        "record_of": RecordOfAction.self,
        "record_log": RecordLogAction.self
    ]
    
    // The natives that drive no device: the run's own control, and the
    // questions over a look.
    private static let controls: [String: any Effect] = [
        "repeat": RepeatAction(),
        "sleep": SleepAction()
    ]
    private static let lookQueries: [String: any Query] = [
        "within": WithinQuery(),
        "in_area": InAreaQuery(),
        "fully_visible": FullyVisibleQuery(),
        "nearest": NearestQuery()
    ]
    
    let library: Value
    
    // What every link holds beside the scenarios.
    package let linkables: [Module]
    
    // MARK: - Initializer
    package init() throws {
        let library = try BinaryEncoding().value(
            from: try YAMLFrontend().depending(on: [Self.typeDeclarations, Self.nativeDeclarations]).document(from: Library.text).document
        )
        
        self.library = library
        self.linkables = [try Loader().load(library), try Self.natives()] + Self.standard
    }
    
    // MARK: - Public
    /// The natives module: its types and what each native takes and gives as
    /// the interfaces declare them, each native carried out by its Swift, whose
    /// parameters name only where it reads each argument.
    static func natives() throws -> Module {
        let types = try Loader().interface(try TextEncoding().value(from: Library.types))
        let declared = try Loader().interface(try TextEncoding().value(from: Library.natives))
        let effects = try effects()
        let queries = try queries()
        
        return try Module(
            types: types.types,
            procedures: declared.procedures.reduce(into: [:]) { procedures, entry in
                let (name, declaration) = entry
                
                if let effect = effects[name] {
                    procedures[name] = Procedure(
                        access: declaration.access,
                        signature: declaration.signature,
                        implementation: effect
                    )
                } else if let query = queries[name] {
                    procedures[name] = Procedure(
                        access: declaration.access,
                        signature: declaration.signature,
                        implementation: query
                    )
                }
            }
        )
    }
    
    /// The Swift of each native that reaches outside the run, by the name the
    /// library calls it.
    static func effects() throws -> [Warp.Name: any Effect] {
        let devices = try deviceActions.map { verb, action in (try native(verb), action.init() as any Effect) }
        let others = try controls.map { verb, effect in (try native(verb), effect) }
        
        return Dictionary(uniqueKeysWithValues: devices + others)
    }
    
    /// The Swift of each native that touches nothing outside the run, by the
    /// name the library calls it.
    static func queries() throws -> [Warp.Name: any Query] {
        Dictionary(uniqueKeysWithValues: try lookQueries.map { verb, query in (try native(verb), query) })
    }
    
    /// The front end a scenario is read with: depending on the scenarios it may
    /// use, each the module of the name it declares, and on the module `Enact`,
    /// the library and the types beside it. The scenarios come first, so the
    /// text a refusal says it stands in is a position among them.
    package func frontend(dependingOn scenarios: [(module: String, text: String)] = []) throws -> YAMLFrontend {
        try YAMLFrontend().depending(
            on: scenarios.map { scenario in .text(scenario.text, module: try WarpYAML.Name(scenario.module)) }
                + [.text(Library.text, module: "Enact"), Self.typeDeclarations]
        )
    }
    
    /// What a run starting at entry may ask the device for, each with the verbs that
    /// ask it.
    package static func requests(reachedFrom entry: Warp.Name, in image: Image) throws -> [DeviceRequest: Set<String>] {
        let reached = try image.reached(from: entry)
        
        return try deviceActions.reduce(into: [:]) { asked, device in
            guard reached.contains(try native(device.key)) else { return }
            
            for operation in device.value.operations {
                asked[DeviceRequest(operation, on: device.value.surface), default: []].insert(device.key)
            }
        }
    }
    
    // MARK: - Private
    /// The name the library calls a verb's native by.
    private static func native(_ verb: String) throws -> Warp.Name {
        try Warp.Name("Enact.Native.\(verb)")
    }
}
