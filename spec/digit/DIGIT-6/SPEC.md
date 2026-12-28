# DIGIT-6: Applications and the environment

Status: accepted
Superseded-By: DIGIT-23
Release: 0.2.0

## Summary

The operations that change what a device runs and what surrounds an application: installing, launching, activating and ending applications, opening URLs, delivering notifications, and setting appearance, permissions, location, the status bar, orientation, the hinge, media, certificates and the keychain.

## Motivation

What an application does depends on the ground it stands on: whether it may use the camera, where the device is, which language it was launched in. Whoever cannot lay that ground depends on whoever used the device last.

## Rules

### Applications

| command | what it does |
|---|---|
| `install-app --udid <udid> --path <path>` | installs an `.app` or an `.ipa` |
| `uninstall-app --udid <udid> --bundle-id <id>` | removes one |
| `launch-app --udid <udid> --bundle-id <id> [--locale <locale>] [--language <language>] [<argument>]...` | launches one, ending it first where it is running, and prints its process id |
| `activate-app --udid <udid> --bundle-id <id>` | brings one to the front as it is, launching it where it is not running, and prints its process id |
| `terminate-app --udid <udid> --bundle-id <id>` | ends one. Nothing happens to one that is not running |
| `app-state --udid <udid> --bundle-id <id>` | prints `not-running`, `background`, or `foreground` for the application the screen shows |
| `open-url --udid <udid> <url>` | opens a URL, a web page or a deep link |
| `push-notification --udid <udid> --bundle-id <id> --payload <json>` | delivers a notification. The APNs payload has an `aps`, and `-` reads it from standard input |
| `list-apps --udid <udid> [--json]` | prints each installed application. In JSON, an object of `bundleID`, `name`, `bundlePath`, `dataContainer` and `installKind`, one of `user`, `user-development`, `user-enterprise`, `system`, `mac` and `unknown` |
| `app-container --udid <udid> --bundle-id <id> [--container <container>]` | prints the folder of one container: `app`, the default, `data`, or the identifier of an App Group |
| `app-groups --udid <udid> --bundle-id <id> [--json]` | prints the App Groups an application is in, each with its folder. In JSON, an object of the folders by group |

`launch-app` and `activate-app` return once the process is there, which may be before the application draws in front, and a read of the screen may then give the application that was in front.

### Settings

| command | values |
|---|---|
| `set-appearance --udid <udid> <value>` | `light`, `dark` |
| `set-content-size --udid <udid> <value>` | `extra-small`, `small`, `medium`, `large`, `extra-large`, `extra-extra-large`, `extra-extra-extra-large`, `accessibility-medium`, `accessibility-large`, `accessibility-extra-large`, `accessibility-extra-extra-large`, `accessibility-extra-extra-extra-large` |
| `set-contrast --udid <udid> <value>` | `standard`, `increased` |
| `set-orientation --udid <udid> <value>` | `portrait`, `portrait-upside-down`, `landscape-left`, `landscape-right` |
| `set-hinge --udid <udid> <value>` | `folded`, `unfolded` |
| `respond-biometric --udid <udid> [<outcome>]` | `match`, the default, `no-match` |

`set-orientation` turns the device. The interface follows where the application turns with it, and the caller waits for that.

`set-hinge` returns once the screen the hinge brings up is on, whether or not the hinge had to move, and fails where it does not come on. A device that does not fold does not support it, and one without a biometric sensor does not support `respond-biometric`.

`set-orientation` and `set-hinge` fail where the device does not answer within 10 seconds. What was asked for can still come about after that, once the device answers.

`set-status-bar --udid <udid>` overrides what the status bar shows, by the options it is given. A part it is not given stays as it was overridden, and given none it clears the override.

| option | values |
|---|---|
| `--time` | the text shown for the time |
| `--data-network` | `hide`, `wifi`, `three-g`, `four-g`, `lte`, `lte-advanced`, `lte-plus`, `five-g`, `five-g-plus`, `five-g-ultra-wideband`, `five-g-ultra-capacity` |
| `--wifi-mode` | `searching`, `failed`, `active` |
| `--wifi-bars` | 0 to 3 |
| `--cellular-mode` | `not-supported`, `searching`, `failed`, `active` |
| `--cellular-bars` | 0 to 4 |
| `--operator` | the text shown for the carrier |
| `--battery-state` | `discharging`, `charging`, `charged` |
| `--battery-level` | 0 to 100 |

The device overrides some options only together: `--wifi-mode` and `--wifi-bars`; `--cellular-mode`, `--cellular-bars` and `--operator`; `--battery-state` and `--battery-level`. Where one is given, another it goes with stays as it was overridden, or where it was not, is overridden too: a mode with `active`, the bars with all of them, the carrier with no name, `--battery-state` with `charged` and `--battery-level` with 100.

**Note.** The framework under Digit fills these in, not the device. They were read in its source, and what the device then draws was not looked at.

### Permissions

`set-privacy --udid <udid> [--bundle-id <id>] <decision> --service <service>...` takes one or more services: `all`, `calendar`, `camera`, `contacts`, `contacts-limited`, `location`, `location-always`, `media-library`, `microphone`, `motion`, `photos`, `photos-add`, `reminders`, `siri`. The decision is `grant`, `revoke` or `reset`. A permission is granted or revoked for an application that is named, and only a reset may be for every application.

### Location

`set-location --udid <udid>` takes one of these.

| options | where the device is |
|---|---|
| `--latitude <latitude> --longitude <longitude>` | at a point, -90 to 90 and -180 to 180 |
| `--scenario <route>` | along a route the device knows, named in any case and with spaces or underscores for hyphens |
| `--waypoint <latitude,longitude>... [--speed <speed>]` | along two or more points in order, at a positive speed in metres per second |
| `--clear` | no longer simulated |

### Media and trust

| command | what it does |
|---|---|
| `add-media --udid <udid> <path>...` | adds one or more photos and videos to the library |
| `add-certificate --udid <udid> <path> [--root]` | adds a certificate to the keychain, or to the trusted roots |
| `reset-keychain --udid <udid>` | empties the keychain. It does not take the trust from a root certificate, which erasing the device does |

### What is refused

A value outside its range, an empty bundle id, an empty list of services or of paths, a file to read that is not there, an unknown route, a URL that is none, as a text with no scheme, and a payload with no `aps` are `argument_refused`.

## Interactions

What a Mac adds to the operations on applications is [DIGIT-15](../DIGIT-15/SPEC.md#applications-on-a-mac).

## Alternatives considered

- **An option of `launch-app` that keeps a running application.** Its arguments, its locale and its language can only be given to a process that starts, so the option would leave them without effect.
- **`launch-app` returning once the application is ready.** What ready means is each application's.

## Notes
