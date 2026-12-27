//
//  NativeTable.swift
//  EnactWarp
//
//  Created by JSilver on 12/27/26.
//

import Digit
import Foundation
import Warp
import WarpStandard
import WarpSyntax

/// The Swift that carries out each native, by the verb it serves.
package struct NativeTable {
    // MARK: - Property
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
    
    // MARK: - Initializer
    package init() {}
    
    // MARK: - Public
    /// The natives module: its types and what each native takes and gives as
    /// the interfaces declare them, each native carried out by its Swift, whose
    /// parameters name only where it reads each argument.
    func module() throws -> Module {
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
    func effects() throws -> [Warp.Name: any Effect] {
        let devices = try Self.deviceActions.map { verb, action in (try native(verb), action.init() as any Effect) }
        let others = try Self.controls.map { verb, effect in (try native(verb), effect) }
        
        return Dictionary(uniqueKeysWithValues: devices + others)
    }
    
    /// The Swift of each native that touches nothing outside the run, by the
    /// name the library calls it.
    func queries() throws -> [Warp.Name: any Query] {
        Dictionary(uniqueKeysWithValues: try Self.lookQueries.map { verb, query in (try native(verb), query) })
    }
    
    /// What a run starting at entry may ask the device for, each with the verbs that
    /// ask it.
    package func requests(reachedFrom entry: Warp.Name, in image: Image) throws -> [DeviceRequest: Set<String>] {
        let reached = try image.reached(from: entry)
        
        return try Self.deviceActions.reduce(into: [:]) { asked, device in
            guard reached.contains(try native(device.key)) else { return }
            
            for operation in device.value.operations {
                asked[DeviceRequest(operation, on: device.value.surface), default: []].insert(device.key)
            }
        }
    }
    
    // MARK: - Private
    /// The name the library calls a verb's native by.
    private func native(_ verb: String) throws -> Warp.Name {
        try Warp.Name("Enact.Native.\(verb)")
    }
}
