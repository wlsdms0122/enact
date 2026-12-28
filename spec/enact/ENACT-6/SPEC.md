# ENACT-6: The other verbs

Status: accepted
Release: 0.2.0

## Summary

The verbs that do to a device what a Digit operation does and add nothing to it: keys, buttons and text, applications, and what surrounds them. This spec gives what each takes. What it does is the operation's.

## Motivation

A scenario lays the ground its procedure stands on, enters text and answers what the system asks, and the build can only check what it is told of each. The operations are already decided, so a verb over one needs no more than its signature and which operation it is.

## Rules

### Keys, buttons and text

| verb | arguments | operation |
|---|---|---|
| `press_key` | `key: String`, `modifiers: Array<Enact.Modifier> = []` | [`press-key`](../../digit/DIGIT-5/SPEC.md#pressing). Spaces and underscores in a key's name are read as hyphens, and a refusal of a name gives the names there are |
| `press_button` | `button: Enact.Button` | `press-button` |
| `type_text` | `text: String` | [`type-text`](../../digit/DIGIT-5/SPEC.md#typing-text) |
| `connect_hardware_keyboard`, `disconnect_hardware_keyboard` | none | [`set-hardware-keyboard`](../../digit/DIGIT-5/SPEC.md#the-hardware-keyboard) |
| `set_keyboard_language` | `language: String` | `set-keyboard-language` |
| `set_pasteboard` | `text: String` | [`set-pasteboard`](../../digit/DIGIT-5/SPEC.md#the-pasteboard) |
| `read_pasteboard` | none, returns `String` | `read-pasteboard` |

| composition | what it is |
|---|---|
| `paste_text(text: String)` | `set_pasteboard`, then command-V. What was on the pasteboard is replaced |
| `clear_text()` | command-A, then delete once. In a field that keeps command-A from selecting, one character is deleted. The software keyboard stays up, and whether the field is empty is read from a look |

### Applications

| verb | arguments | operation |
|---|---|---|
| `install_app` | `path: String` | [`install-app`](../../digit/DIGIT-23/SPEC.md#applications) |
| `uninstall_app`, `terminate_app` | `bundle_id: String` | `uninstall-app`, `terminate-app` |
| `launch_app` | `bundle_id: String`, `args: Array<String> = []`, `locale: String?`, `language: String?` | `launch-app` |
| `activate_app` | `bundle_id: String` | `activate-app` |
| `app_state` | `bundle_id: String`, returns `Enact.AppState` | `app-state` |
| `open_url` | `url: String` | `open-url` |
| `push_notification` | `bundle_id: String`, `payload: Dictionary<String, Any>` | `push-notification` |

### The environment

| verb | arguments | operation |
|---|---|---|
| `set_appearance` | `value: Enact.Appearance` | [`set-appearance`](../../digit/DIGIT-23/SPEC.md#settings) |
| `set_content_size` | `value: Enact.ContentSize` | `set-content-size` |
| `set_contrast` | `value: Enact.Contrast` | `set-contrast` |
| `set_orientation` | `value: Enact.Orientation` | `set-orientation` |
| `fold`, `unfold` | none | `set-hinge` |
| `set_hinge_angle` | `degrees: Double` | [`set-hinge-angle`](../../digit/DIGIT-12/SPEC.md) |
| `hinge_angle` | none, returns `Double` | [`hinge-angle`](../../digit/DIGIT-12/SPEC.md) |
| `respond_biometric` | `outcome: Enact.BiometricOutcome = match` | `respond-biometric` |
| `set_status_bar` | each optional: `time: String`, `data_network: Enact.DataNetwork`, `wifi_mode: Enact.WifiMode`, `wifi_bars: Int`, `cellular_mode: Enact.CellularMode`, `cellular_bars: Int`, `operator_name: String`, `battery_state: Enact.BatteryState`, `battery_level: Int` | `set-status-bar`, by the option of each. With none of them it is `argument_refused` |
| `clear_status_bar` | none | `set-status-bar` with no option |
| `set_privacy` | `action: Enact.PrivacyDecision`, `service: Array<Enact.PrivacyService>`, `bundle_id: String` | [`set-privacy`](../../digit/DIGIT-23/SPEC.md#permissions) |
| `reset_privacy` | `service: Array<Enact.PrivacyService>` | `set-privacy` with `reset`, for every application |
| `set_location` | `lat: Double`, `lon: Double` | [`set-location`](../../digit/DIGIT-23/SPEC.md#location) at a point |
| `set_location_route` | `route: String` | `set-location` along a route |
| `set_location_waypoints` | `waypoints: Array<Enact.Coordinate>`, `speed: Double?` | `set-location` along points |
| `clear_location` | none | `set-location` with `--clear` |
| `add_media` | `paths: Array<String>` | [`add-media`](../../digit/DIGIT-23/SPEC.md#media-and-trust) |
| `add_certificate`, `add_root_certificate` | `path: String` | `add-certificate`, the second with `--root` |
| `reset_keychain` | none | `reset-keychain` |
| `is_app_accessibility_enabled` | none, returns `Bool` | [`app-accessibility`](../../digit/DIGIT-22/SPEC.md#application-accessibility) |
| `enable_app_accessibility`, `disable_app_accessibility` | none | `set-app-accessibility` |

`Enact.Coordinate` is a struct of `lat` and `lon`, each a `Double`.

## Interactions

How a word of an operation is spelled in a scenario is [ENACT-3](../ENACT-3/SPEC.md#words). The software keyboard coming up is waited for as any element is, its keys being snapshots whose role is `key` ([ENACT-7](../ENACT-7/SPEC.md#waiting-for-an-element)).

## Alternatives considered

- **A default bundle identifier for the whole scenario.** A verb that reads it from elsewhere says something other than what its call shows.
- **A verb that types into a field and checks what it holds.** Tapping, waiting for the keyboard and reading a field are verbs already, and what the field should hold is the scenario's.

## Notes

**Note.** `launch_app` and `activate_app` return before the application has drawn in front, so a scenario waits for what its screen shows. No verb tells whether a hardware keyboard is connected, so a scenario that types disconnects it first. `paste_text` is the fast way to enter text, and the way for text no keyboard of the device types.

**Note.** `hinge_angle` can stay a few degrees short of the angle set ([DIGIT-12](../../digit/DIGIT-12/SPEC.md#notes)), so a scenario waits for what the screen shows and not for the angle.

**Note.** `paste_text` and `clear_text` press V and A by their places in the US layout. In a language whose layout has other letters there, as French has Q in the place of A, they press another command.

**Note.** What is typed into a web page is not checked as it is typed, so a scenario that needs it there waits for it.
