//
//  Library.swift
//  EnactWarp
//
//  Written by tool/embed-library.sh. Edit lib/ and run it again.
//

import Foundation

/// The texts of `lib/`, as they stand in the repository.
enum Library {
    /// `lib/Enact.yaml`
    static let text = """
        # Enact's grammar: the verbs a scenario writes, each over the native verb a
        # run lends it, with its parameters named and its defaults.
        name: Enact
        uses: [Enact, Native]
        
        procedures:
          tap:
            description: Taps a snapshot, at its middle or at a point given as fractions of its frame. A disabled snapshot, one with no width or no height, a point off the screen, or a point where what answers is neither the snapshot nor inside it, is reference_unfit.
            access: public
            parameters:
              - on: { type: "Enact.Snapshot", hint: "what to tap, from a look" }
              - at: { type: "Enact.Point?", hint: "fractions of its frame, its middle where left out" }
            failing: [device_refused, argument_refused, reference_unfit]
            result:
              call:
                procedure: Enact.Native.tap
                arguments: [ { ref: on }, { ref: at } ]
        
          tap_point:
            description: Taps a point of the screen, given as fractions of it, for what no look can name.
            access: public
            parameters:
              - at: { type: "Enact.Point", hint: "fractions of the screen" }
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.tap_point
                arguments: [ { ref: at } ]
        
          long_press:
            description: Holds a press on a snapshot for duration seconds. A disabled snapshot, one with no width or no height, a point off the screen, or a point where what answers is neither the snapshot nor inside it, is reference_unfit.
            access: public
            parameters:
              - on: { type: "Enact.Snapshot", hint: "what to press, from a look" }
              - at: { type: "Enact.Point?", hint: "fractions of its frame, its middle where left out" }
              - duration: { type: "Double", default: 0.5, hint: "seconds the press is held" }
            failing: [device_refused, argument_refused, reference_unfit]
            result:
              call:
                procedure: Enact.Native.long_press
                arguments: [ { ref: on }, { ref: at }, { ref: duration } ]
        
          type_text:
            description: Types text by tapping the keys of the software keyboard on the screen, into whatever it types into, in any keyboard the device has, Korean on the two-set keys. Fails with no software keyboard on the screen; a connected hardware keyboard keeps it away, and a keyboard still coming up is waited for with wait_for on an element whose role is key. A character no keyboard of the device has is refused before anything is typed. The keyboard is left as it was found.
            access: public
            parameters:
              - text: String
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.type_text
                arguments: [ { ref: text } ]
        
          move_slider:
            description: Drags a slider's thumb along its rail to value, a fraction from 0 to 1.
            access: public
            parameters:
              - on: { type: "Enact.Snapshot", hint: "a slider, from a look" }
              - value: { type: "Double", hint: "where the thumb ends, a fraction of the rail" }
            failing: [device_refused, argument_refused, reference_unfit]
            result:
              call:
                procedure: Enact.Native.move_slider
                arguments: [ { ref: on }, { ref: value } ]
        
          press_key:
            description: Presses a key, named or a character, with modifiers held.
            access: public
            parameters:
              - key: { type: "String", hint: "a character, or a key's name such as return or page-up" }
              - modifiers: { type: "Array<Enact.Modifier>", default: [] }
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.press_key
                arguments: [ { ref: key }, { ref: modifiers } ]
        
          press_button:
            description: Presses a hardware button.
            access: public
            parameters:
              - button: Enact.Button
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.press_button
                arguments: [ { ref: button } ]
        
          long_press_button:
            description: Holds a hardware button down for duration seconds. What the device does with it is its own, as a side button held is not one pressed.
            access: public
            parameters:
              - button: Enact.Button
              - duration: { type: "Double", default: 1.0, hint: "seconds the button is held" }
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.long_press_button
                arguments: [ { ref: button }, { ref: duration } ]
        
          swipe:
            description: Swipes across the screen so its content moves in direction.
            access: public
            parameters:
              - direction: Enact.Direction
              - duration: { type: "Double", default: 0.2, hint: "seconds the stroke takes" }
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.swipe
                arguments: [ { ref: direction }, { ref: duration } ]
        
          swipe_between:
            description: Swipes from one point to another, each given as fractions of the screen.
            access: public
            parameters:
              - from: { type: "Enact.Point", hint: "fractions of the screen" }
              - to: { type: "Enact.Point", hint: "fractions of the screen" }
              - duration: { type: "Double", default: 0.2, hint: "seconds the stroke takes" }
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.swipe_between
                arguments: [ { ref: from }, { ref: to }, { ref: duration } ]
        
          swipe_on:
            description: Swipes inside a snapshot so its content moves in direction, across the part of it the screen shows.
            access: public
            parameters:
              - on: { type: "Enact.Snapshot", hint: "what to swipe in, such as a list, from a look" }
              - direction: Enact.Direction
              - duration: { type: "Double", default: 0.2, hint: "seconds the stroke takes" }
            failing: [device_refused, argument_refused, reference_unfit]
            result:
              call:
                procedure: Enact.Native.swipe_on
                arguments: [ { ref: on }, { ref: direction }, { ref: duration } ]
        
          drag:
            description: Presses at one point, moves to another and lets go at rest, each given as fractions of the screen, so content dragged moves as far as the stroke and stops.
            access: public
            parameters:
              - from: { type: "Enact.Point", hint: "fractions of the screen" }
              - to: { type: "Enact.Point", hint: "fractions of the screen" }
              - duration: { type: "Double", default: 0.2, hint: "seconds the move takes" }
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.drag
                arguments: [ { ref: from }, { ref: to }, { ref: duration } ]
        
          drag_on:
            description: Drags inside a snapshot so its content moves in direction, across the part of it the screen shows, and lets go at rest, so the content moves as far as the stroke and stops.
            access: public
            parameters:
              - on: { type: "Enact.Snapshot", hint: "what to drag in, such as a list, from a look" }
              - direction: Enact.Direction
              - duration: { type: "Double", default: 0.2, hint: "seconds the move takes" }
            failing: [device_refused, argument_refused, reference_unfit]
            result:
              call:
                procedure: Enact.Native.drag_on
                arguments: [ { ref: on }, { ref: direction }, { ref: duration } ]
        
          drag_toward:
            description: Drags inside a snapshot so an element in it moves toward the middle of the part the screen shows, along each way it is not already inside that part and is shorter than it, and lets go at rest. One stroke moves no further than a drag_on's, and a move under about 10 points, too short to read as a drag, is not made. An element with no width or no height is reference_unfit, as nothing says which way it is.
            access: public
            parameters:
              - on: { type: "Enact.Snapshot", hint: "what to drag in, such as a list, from a look" }
              - element: { type: "Enact.Snapshot", hint: "what to bring in, from a look, on the screen or off it" }
            failing: [device_refused, argument_refused, reference_unfit]
            result:
              call:
                procedure: Enact.Native.drag_toward
                arguments: [ { ref: on }, { ref: element } ]
        
          drag_path:
            description: Presses at the first point, goes through every other in turn without lifting, at one speed, and lets go at rest at the last, so a signature or a pattern is one stroke. The line between two points is straight, and a curve is points close together. The finger rests a thirtieth of a second at each point it passes, so an app that reads touches once a frame reads it there. With so many points that the rests would take more than half of duration they are shorter, and a corner among them may be missed, so give one that matters a longer duration.
            access: public
            parameters:
              - points: { type: "Array<Enact.Point>", hint: "two or more, each fractions of the screen" }
              - duration: { type: "Double", default: 1.0, hint: "seconds from the first point to the last" }
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.drag_path
                arguments: [ { ref: points }, { ref: duration } ]
        
          gesture:
            description: Any whole movement of one finger, for what no other verb is. It goes down at from, takes each step in order and lifts right after the last. A move goes to a point in a straight line over its duration, and a rest stays where the finger is. A rest and then a move is a finger held before it drags, and a rest at the end lets go of content where it is rather than flinging it.
            access: public
            parameters:
              - from: { type: "Enact.Point", hint: "fractions of the screen" }
              - steps: { type: "Array<Enact.GestureStep>", hint: "one or more, each { case: { move: { to, duration } } } or { case: { rest: { duration } } }, to in fractions of the screen and duration in seconds" }
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.gesture
                arguments: [ { ref: from }, { ref: steps } ]
        
          two_finger_drag:
            description: Presses with two fingers at once, moves each from one point to another over the same time and lets both go at rest. A pinch, a spread, a rotation or a two-finger scroll, by where the fingers go.
            access: public
            parameters:
              - first: { type: "Enact.Stroke", hint: "where the first finger goes, { struct: { from, to } }, each a point of the screen" }
              - second: { type: "Enact.Stroke", hint: "where the second finger goes" }
              - duration: { type: "Double", default: 0.5, hint: "seconds the move takes" }
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.two_finger_drag
                arguments: [ { ref: first }, { ref: second }, { ref: duration } ]
        
          pinch:
            description: Spreads or closes two fingers over a snapshot, so the distance between them ends scale times what it began as, across the part of it the screen shows. An application can read a little less than scale, so what came of it is read from a look.
            access: public
            parameters:
              - on: { type: "Enact.Snapshot", hint: "what to pinch, such as a map, from a look" }
              - scale: { type: "Double", hint: "above 1 to spread, below 1 to close" }
              - duration: { type: "Double", default: 0.5, hint: "seconds the move takes" }
            failing: [device_refused, argument_refused, reference_unfit]
            result:
              call:
                procedure: Enact.Native.pinch
                arguments: [ { ref: on }, { ref: scale }, { ref: duration } ]
        
          click:
            description: Clicks a snapshot in the window of a Mac it was read in, at its middle or at a point given as fractions of its frame, the pointer and the application in front left as they were. A snapshot read in no window, a disabled one, one with no width or no height, a point off the window, or a point where what answers is neither the snapshot nor inside it, is reference_unfit.
            access: public
            parameters:
              - on: { type: "Enact.Snapshot", hint: "what to click, from a look_at" }
              - at: { type: "Enact.Point?", hint: "fractions of its frame, its middle where left out" }
              - modifiers: { type: "Array<Enact.Modifier>", default: [] }
            failing: [device_refused, argument_refused, reference_unfit]
            result:
              call:
                procedure: Enact.Native.click
                arguments: [ { ref: on }, { ref: at }, { ref: modifiers } ]
        
          double_click:
            description: Double-clicks a snapshot in the window of a Mac it was read in, at its middle or at a point given as fractions of its frame, the pointer and the application in front left as they were. A snapshot read in no window, a disabled one, one with no width or no height, a point off the window, or a point where what answers is neither the snapshot nor inside it, is reference_unfit.
            access: public
            parameters:
              - on: { type: "Enact.Snapshot", hint: "what to click, from a look_at" }
              - at: { type: "Enact.Point?", hint: "fractions of its frame, its middle where left out" }
              - modifiers: { type: "Array<Enact.Modifier>", default: [] }
            failing: [device_refused, argument_refused, reference_unfit]
            result:
              call:
                procedure: Enact.Native.double_click
                arguments: [ { ref: on }, { ref: at }, { ref: modifiers } ]
        
          right_click:
            description: Clicks with the right button a snapshot in the window of a Mac it was read in, at its middle or at a point given as fractions of its frame, the pointer and the application in front left as they were. A snapshot read in no window, a disabled one, one with no width or no height, a point off the window, or a point where what answers is neither the snapshot nor inside it, is reference_unfit.
            access: public
            parameters:
              - on: { type: "Enact.Snapshot", hint: "what to click, from a look_at" }
              - at: { type: "Enact.Point?", hint: "fractions of its frame, its middle where left out" }
              - modifiers: { type: "Array<Enact.Modifier>", default: [] }
            failing: [device_refused, argument_refused, reference_unfit]
            result:
              call:
                procedure: Enact.Native.right_click
                arguments: [ { ref: on }, { ref: at }, { ref: modifiers } ]
        
          drag_pointer:
            description: Presses a button of the pointer at the first point of a window of a Mac, goes through every other in turn at one speed with the button held, and lets go right as it gets to the last. Two points are a straight line, and a curve is points close together. It selects, draws, moves or resizes what it is dragged over; scroll_by moves content. At each point it passes the pointer rests a thirtieth of a second, or less where the rests would take more than half of duration.
            access: public
            parameters:
              - window: { type: "Enact.Window", hint: "from windows" }
              - points: { type: "Array<Enact.Point>", hint: "two or more, each fractions of the window" }
              - duration: { type: "Double", default: 0.5, hint: "seconds from the first point to the last" }
              - button: { type: "Enact.PointerButton", default: { case: left } }
              - modifiers: { type: "Array<Enact.Modifier>", default: [] }
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.drag_pointer
                arguments: [ { ref: window }, { ref: points }, { ref: duration }, { ref: button }, { ref: modifiers } ]
        
          pointer_gesture:
            description: Any whole movement of the pointer with a button held in a window of a Mac, for what drag_pointer is not. The button goes down at from, the pointer takes each step in order, and the button lets go right after the last. A move goes to a point in a straight line over its duration, and a rest stays where the pointer is, as over a folder until it opens. Rests alone are a button held in one place.
            access: public
            parameters:
              - window: { type: "Enact.Window", hint: "from windows" }
              - from: { type: "Enact.Point", hint: "fractions of the window" }
              - steps: { type: "Array<Enact.GestureStep>", hint: "one or more, each { case: { move: { to, duration } } } or { case: { rest: { duration } } }, to in fractions of the window and duration in seconds" }
              - button: { type: "Enact.PointerButton", default: { case: left } }
              - modifiers: { type: "Array<Enact.Modifier>", default: [] }
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.pointer_gesture
                arguments: [ { ref: window }, { ref: from }, { ref: steps }, { ref: button }, { ref: modifiers } ]
        
          scroll_by:
            description: Turns the wheel over a snapshot in the window of a Mac it was read in, at the middle of the part the window shows or at a point given as fractions of its frame. How far the content moves for it is the application's. A snapshot read in no window or that the window shows nothing of, or a point off the window, is reference_unfit.
            access: public
            parameters:
              - on: { type: "Enact.Snapshot", hint: "what to scroll, such as a list, from a look_at" }
              - at: { type: "Enact.Point?", hint: "fractions of its frame, the middle of the part shown where left out" }
              - x: { type: Int, hint: "points, above 0 for what is to the right" }
              - y: { type: Int, hint: "points, above 0 for what is below" }
              - modifiers: { type: "Array<Enact.Modifier>", default: [] }
            failing: [device_refused, argument_refused, reference_unfit]
            result:
              call:
                procedure: Enact.Native.scroll_by
                arguments: [ { ref: on }, { ref: at }, { ref: x }, { ref: y }, { ref: modifiers } ]
        
          press_key_in:
            description: Presses a key, named or a character, in a window of a Mac, with modifiers held. It goes to whatever has the keyboard in the window, and what it types is by the input source the Mac is set to, so text is entered by insert_text.
            access: public
            parameters:
              - window: { type: "Enact.Window", hint: "from windows" }
              - key: { type: "String", hint: "a character, or a key's name such as return or page-up" }
              - modifiers: { type: "Array<Enact.Modifier>", default: [] }
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.press_key_in
                arguments: [ { ref: window }, { ref: key }, { ref: modifiers } ]
        
          insert_text:
            description: Enters text as it is written into whatever has the keyboard in a window of a Mac, whatever input source the Mac is set to. Whether anything took it is read from a look_at.
            access: public
            parameters:
              - window: { type: "Enact.Window", hint: "from windows" }
              - text: { type: "String", hint: "not empty" }
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.insert_text
                arguments: [ { ref: window }, { ref: text } ]
        
          perform_action:
            description: Has a snapshot do one of its actions, where it was read, on the screen of a simulator or in a window of a Mac. On a simulator the actions are those the application names, as Archive on a row of mail. A window need not be shown, so a button of a minimized window is pressed by press. There it opens a context menu by show-menu too, and reaches what is in an open menu or a sheet, which a click does not. An action that is not among the snapshot's, and what a tap is refused for but a point off a window, is reference_unfit.
            access: public
            parameters:
              - on: { type: "Enact.Snapshot", hint: "what does it, from a look" }
              - action: { type: "String", hint: "one of its actions" }
            failing: [device_refused, argument_refused, reference_unfit]
            result:
              call:
                procedure: Enact.Native.perform_action
                arguments: [ { ref: on }, { ref: action } ]
        
          menu_items:
            description: Every item of the menus of a running application on a Mac that opens no other menu, by the titles that lead to it from the menu bar, and with what it is marked with, as a check mark, or none.
            access: public
            parameters:
              - bundle_id: String
            returns: "Array<Enact.MenuItem>"
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.menu_items
                arguments: [ { ref: bundle_id } ]
        
          choose_menu:
            description: Chooses an item from the menus of a running application on a Mac, which stays where it is.
            access: public
            parameters:
              - bundle_id: String
              - path: { type: "Array<String>", hint: "the titles that lead to it, as [File, Export, PDF…]" }
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.choose_menu
                arguments: [ { ref: bundle_id }, { ref: path } ]
        
          respond_biometric:
            description: Answers a Face ID or Touch ID prompt.
            access: public
            parameters:
              - outcome: { type: "Enact.BiometricOutcome", default: { case: match } }
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.respond_biometric
                arguments: [ { ref: outcome } ]
        
          launch_app:
            description: Launches an app, with arguments, and a locale and a language where given. An app already running is terminated and launched anew. It returns once the app's process starts, and until the app draws, a look reads the app that was in front or none of this one, so wait_for what its first screen shows; app_state tells whether it is in front yet.
            access: public
            parameters:
              - bundle_id: String
              - args: { type: "Array<String>", default: [], hint: "arguments the app is launched with" }
              - locale: "String?"
              - language: "String?"
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.launch_app
                arguments: [ { ref: bundle_id }, { ref: args }, { ref: locale }, { ref: language } ]
        
          activate_app:
            description: Brings an app to the front as it is, or launches it where it is not running. It returns before the app is drawn in front, so wait_for what its screen shows.
            access: public
            parameters:
              - bundle_id: String
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.activate_app
                arguments: [ { ref: bundle_id } ]
        
          terminate_app:
            description: Terminates an app.
            access: public
            parameters:
              - bundle_id: String
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.terminate_app
                arguments: [ { ref: bundle_id } ]
        
          app_state:
            description: Whether an app is not running, in the background, or in the foreground, the app the screen shows. It reads the screen once.
            access: public
            parameters:
              - bundle_id: String
            returns: "Enact.AppState"
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.app_state
                arguments: [ { ref: bundle_id } ]
        
          uninstall_app:
            description: Uninstalls an app.
            access: public
            parameters:
              - bundle_id: String
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.uninstall_app
                arguments: [ { ref: bundle_id } ]
        
          install_app:
            description: Installs the app at path.
            access: public
            parameters:
              - path: { type: "String", hint: "an .app or .ipa on this machine" }
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.install_app
                arguments: [ { ref: path } ]
        
          open_url:
            description: Opens a URL, a web page or a deep link.
            access: public
            parameters:
              - url: String
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.open_url
                arguments: [ { ref: url } ]
        
          push_notification:
            description: Delivers a push notification to an app.
            access: public
            parameters:
              - bundle_id: String
              - payload: { type: "Dictionary<String, Any>", hint: "the APNs payload, { dictionary: { aps: { dictionary: { alert: Hi } } } }" }
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.push_notification
                arguments: [ { ref: bundle_id }, { ref: payload } ]
        
          set_appearance:
            description: Sets light or dark appearance.
            access: public
            parameters:
              - value: Enact.Appearance
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.set_appearance
                arguments: [ { ref: value } ]
        
          set_content_size:
            description: Sets the preferred text size.
            access: public
            parameters:
              - value: Enact.ContentSize
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.set_content_size
                arguments: [ { ref: value } ]
        
          set_contrast:
            description: Sets standard or increased contrast.
            access: public
            parameters:
              - value: Enact.Contrast
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.set_contrast
                arguments: [ { ref: value } ]
        
          set_privacy:
            description: Grants, revokes or resets an app's access to services.
            access: public
            parameters:
              - action: Enact.PrivacyDecision
              - service: "Array<Enact.PrivacyService>"
              - bundle_id: String
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.set_privacy
                arguments: [ { ref: action }, { ref: service }, { ref: bundle_id } ]
        
          reset_privacy:
            description: Resets every app's access to services.
            access: public
            parameters:
              - service: "Array<Enact.PrivacyService>"
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.reset_privacy
                arguments: [ { ref: service } ]
        
          set_location:
            description: Puts the device at a latitude and longitude.
            access: public
            parameters:
              - lat: Double
              - lon: Double
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.set_location
                arguments: [ { ref: lat }, { ref: lon } ]
        
          set_location_route:
            description: Moves the device along a named route.
            access: public
            parameters:
              - route: { type: "String", hint: "a route the simulator knows, such as City Run" }
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.set_location_route
                arguments: [ { ref: route } ]
        
          set_location_waypoints:
            description: Moves the device from each waypoint to the next, in order.
            access: public
            parameters:
              - waypoints: { type: "Array<Enact.Coordinate>", hint: "two or more, each { struct: { lat: 37.5, lon: 127 } }" }
              - speed: { type: "Double?", hint: "metres per second, the simulator's own when left out" }
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.set_location_waypoints
                arguments: [ { ref: waypoints }, { ref: speed } ]
        
          clear_location:
            description: Stops simulating a location.
            access: public
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.clear_location
        
          set_status_bar:
            description: Overrides what the status bar shows.
            access: public
            parameters:
              - time: "String?"
              - data_network: "Enact.DataNetwork?"
              - wifi_mode: "Enact.WifiMode?"
              - wifi_bars: { type: "Int?", hint: "0 to 3" }
              - cellular_mode: "Enact.CellularMode?"
              - cellular_bars: { type: "Int?", hint: "0 to 4" }
              - operator_name: "String?"
              - battery_state: "Enact.BatteryState?"
              - battery_level: { type: "Int?", hint: "0 to 100" }
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.set_status_bar
                arguments:
                  - { ref: time }
                  - { ref: data_network }
                  - { ref: wifi_mode }
                  - { ref: wifi_bars }
                  - { ref: cellular_mode }
                  - { ref: cellular_bars }
                  - { ref: operator_name }
                  - { ref: battery_state }
                  - { ref: battery_level }
        
          clear_status_bar:
            description: Gives the status bar back to the device.
            access: public
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.clear_status_bar
        
          set_orientation:
            description: Turns the device. The interface follows where the app turns with it.
            access: public
            parameters:
              - value: Enact.Orientation
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.set_orientation
                arguments: [ { ref: value } ]
        
          fold:
            description: Folds a device that folds, and returns once its outer screen is on.
            access: public
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.fold
        
          unfold:
            description: Unfolds a device that folds, and returns once its inner screen is on.
            access: public
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.unfold
        
          set_hinge_angle:
            description: Has a device that folds turn its hinge to an angle, and returns while it still turns. Which screen comes on is waited for by a look.
            access: public
            parameters:
              - degrees: { type: "Double", hint: "0 closed to 180 flat" }
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.set_hinge_angle
                arguments: [ { ref: degrees } ]
        
          hinge_angle:
            description: The angle of the hinge the device last told of, in degrees, 0 closed to 180 flat. At rest in between it can be a few degrees short of the one set.
            access: public
            returns: Double
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.hinge_angle
        
          connect_hardware_keyboard:
            description: Connects the hardware keyboard, which hides the software keyboard, until it is disconnected or the run ends.
            access: public
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.connect_hardware_keyboard
        
          disconnect_hardware_keyboard:
            description: Disconnects the hardware keyboard, so a field with the focus shows the software keyboard.
            access: public
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.disconnect_hardware_keyboard
        
          set_keyboard_language:
            description: Sets the language of the hardware keyboard, a tag such as ko, en-US or zh-Hans, and what its keys type with it. The app in front follows where the scenario connected the hardware keyboard; without one an app already running may keep the layout it had. A keyboard the device does not have yet is added to its keyboards.
            access: public
            parameters:
              - language: String
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.set_keyboard_language
                arguments: [ { ref: language } ]
        
          is_app_accessibility_enabled:
            description: Whether application accessibility is on. An app serves the elements a look reads only while it is.
            access: public
            returns: Bool
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.is_app_accessibility_enabled
        
          enable_app_accessibility:
            description: Turns application accessibility on. A look, or anything else that reads the screen, turns it on itself where it is off.
            access: public
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.enable_app_accessibility
        
          disable_app_accessibility:
            description: Turns application accessibility off, as a device is left after a run. Apps already serving their elements keep serving them, and the next read of the screen turns it on again.
            access: public
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.disable_app_accessibility
        
          add_media:
            description: Adds photos and videos to the library.
            access: public
            parameters:
              - paths: { type: "Array<String>", hint: "files on this machine" }
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.add_media
                arguments: [ { ref: paths } ]
        
          add_certificate:
            description: Adds a certificate to the keychain.
            access: public
            parameters:
              - path: { type: "String", hint: "a certificate file on this machine" }
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.add_certificate
                arguments: [ { ref: path } ]
        
          add_root_certificate:
            description: Adds a certificate to the trusted root store, so the device trusts what it signs, as a proxy's.
            access: public
            parameters:
              - path: { type: "String", hint: "a certificate file on this machine" }
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.add_root_certificate
                arguments: [ { ref: path } ]
        
          reset_keychain:
            description: Empties the keychain. A certificate trusted as a root stays trusted until the device is erased.
            access: public
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.reset_keychain
        
          screenshot:
            description: Saves a screenshot in the out dir and returns where.
            access: public
            parameters:
              - name: { type: "String?", hint: "a file name, shot where left out" }
            returns: String
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.screenshot
                arguments: [ { ref: name } ]
        
          screenshot_of:
            description: Saves a picture of a window of a Mac alone, without what covers it, in the out dir and returns where.
            access: public
            parameters:
              - window: { type: "Enact.Window", hint: "from windows" }
              - name: { type: "String?", hint: "a file name, shot where left out" }
            returns: String
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.screenshot_of
                arguments: [ { ref: window }, { ref: name } ]
        
          set_pasteboard:
            description: Puts text on the pasteboard, and is device_refused where the pasteboard does not read it back.
            access: public
            parameters:
              - text: String
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.set_pasteboard
                arguments: [ { ref: text } ]
        
          read_pasteboard:
            description: Reads the text on the pasteboard.
            access: public
            returns: String
            failing: [device_refused, argument_refused]
            result: { call: { procedure: Enact.Native.read_pasteboard } }
        
        
          look:
            description: Reads the screen once, its size and every element on it in reading order, each before the elements inside it. What another process draws inside the app, as a web view's content, is found by pressing at points a grid apart and follows the app's own elements, one by one with none inside another, so an element smaller than the grid can be missed.
            access: public
            returns: Enact.Screen
            failing: [device_refused, argument_refused]
            result: { call: { procedure: Enact.Native.look } }
        
          element_at:
            description: Reads the element accessibility answers with at a point of the screen, given as fractions of it, or none where nothing answers. It stands in no look, so its index_path is empty.
            access: public
            parameters:
              - at: { type: "Enact.Point", hint: "fractions of the screen" }
            returns: "Enact.Snapshot?"
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.element_at
                arguments: [ { ref: at } ]
        
          windows:
            description: The windows of an application on a Mac, or of every one, those shown first from the front to the back. key_window is the one its application sends its keys to, which are the person's only while the application is in front. An application that has none yet, as one still launching, gives an empty list.
            access: public
            parameters:
              - bundle_id: { type: "String?", hint: "every application where left out" }
            returns: "Array<Enact.Window>"
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.windows
                arguments: [ { ref: bundle_id } ]
        
          look_at:
            description: Reads a window of a Mac once, as look reads a screen, its size and every element in it, covered or minimized as well as shown. Points and frames are from its top left. What a web page holds can be missing from the first read of its window, so it is waited for with wait_for_in.
            access: public
            parameters:
              - window: { type: "Enact.Window", hint: "from windows" }
            returns: Enact.Screen
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.look_at
                arguments: [ { ref: window } ]
        
          element_in:
            description: Reads the element that answers at a point of a window of a Mac, given as fractions of it, or none where nothing answers. It stands in no look, so its index_path is empty.
            access: public
            parameters:
              - window: { type: "Enact.Window", hint: "from windows" }
              - at: { type: "Enact.Point", hint: "fractions of the window" }
            returns: "Enact.Snapshot?"
            failing: [device_refused, argument_refused]
            result:
              call:
                procedure: Enact.Native.element_in
                arguments: [ { ref: window }, { ref: at } ]
        
          within:
            description: The snapshots that sit inside a container at any depth, as the tree of one look says.
            access: public
            const: true
            isolated: true
            parameters:
              - elements: "Array<Enact.Snapshot>"
              - in: { type: "Enact.Snapshot", hint: "the container, from the same look" }
            returns: "Array<Enact.Snapshot>"
            result:
              call:
                procedure: Enact.Native.within
                arguments: [ { ref: elements }, { ref: in } ]
        
          in_area:
            description: The snapshots whose frame meets an area of the screen.
            access: public
            const: true
            isolated: true
            parameters:
              - elements: "Array<Enact.Snapshot>"
              - area: { type: "Enact.Frame", hint: "fractions of the screen's width and height" }
              - screen: { type: "Enact.Screen", hint: "the look the snapshots came from" }
            returns: "Array<Enact.Snapshot>"
            failing: [argument_refused]
            result:
              call:
                procedure: Enact.Native.in_area
                arguments: [ { ref: elements }, { ref: area }, { ref: screen } ]
        
          fully_visible:
            description: The snapshots a container shows whole, each inside the part of the container the screen shows. One with no width or no height is shown nowhere.
            access: public
            const: true
            isolated: true
            parameters:
              - elements: "Array<Enact.Snapshot>"
              - in: { type: "Enact.Snapshot", hint: "the container, such as a list" }
              - screen: { type: "Enact.Screen", hint: "the look the snapshots came from" }
            returns: "Array<Enact.Snapshot>"
            result:
              call:
                procedure: Enact.Native.fully_visible
                arguments: [ { ref: elements }, { ref: in }, { ref: screen } ]
        
          nearest:
            description: The snapshots ordered by how far the middle of each is from a point of the screen, the nearest first, and those with no width or no height last.
            access: public
            const: true
            isolated: true
            parameters:
              - elements: "Array<Enact.Snapshot>"
              - to: { type: "Enact.Point", hint: "fractions of the screen's width and height" }
              - screen: { type: "Enact.Screen", hint: "the look the snapshots came from" }
            returns: "Array<Enact.Snapshot>"
            failing: [argument_refused]
            result:
              call:
                procedure: Enact.Native.nearest
                arguments: [ { ref: elements }, { ref: to }, { ref: screen } ]
        
          screen_point:
            description: The point of the screen at fractions of a snapshot's frame, as fractions of the screen, for a verb that takes one, as element_at, tap_point, drag_path, gesture, drag_pointer and pointer_gesture. The fractions may fall outside the frame, beside it, as a menu shown under a field stands.
            access: public
            const: true
            isolated: true
            parameters:
              - on: { type: "Enact.Snapshot", hint: "the element the point is given against, from a look" }
              - at: { type: "Enact.Point", hint: "fractions of its frame, below 0 or above 1 for outside it" }
              - screen: { type: "Enact.Screen", hint: "the look the snapshot came from" }
            returns: "Enact.Point"
            result:
              struct:
                x: { of: { of: { ref: on.frame.x }, plus: { of: { ref: on.frame.width }, times: { ref: at.x } } }, divided_by: { ref: screen.width } }
                y: { of: { of: { ref: on.frame.y }, plus: { of: { ref: on.frame.height }, times: { ref: at.y } } }, divided_by: { ref: screen.height } }
        
          record:
            description: Records video of the device while body runs into the out dir, and returns what body returned.
            access: public
            parameters:
              - name: { type: String?, hint: "a file name, video where left out" }
              - body: { type: "() throws -> some Result", hint: "what is recorded" }
            returns: some Result
            failing: anything
            result:
              call:
                procedure: Enact.Native.record
                arguments: [ { ref: name }, { ref: body } ]
        
          record_of:
            description: Records video of a window of a Mac alone while body runs into the out dir, and returns what body returned. It goes on while the window is covered, minimized or on another Space, and holds its last frame while the Mac is locked. A window that closes ends it, and the call is recording_failed once body is done.
            access: public
            parameters:
              - window: { type: "Enact.Window", hint: "from windows" }
              - name: { type: String?, hint: "a file name, video where left out" }
              - body: { type: "() throws -> some Result", hint: "what is recorded" }
            returns: some Result
            failing: anything
            result:
              call:
                procedure: Enact.Native.record_of
                arguments: [ { ref: window }, { ref: name }, { ref: body } ]
        
          record_log:
            description: Writes the device's log stream while body runs into the out dir, and returns what body returned.
            access: public
            parameters:
              - name: { type: String?, hint: "a file name, log where left out" }
              - predicate: { type: String?, hint: "a log stream predicate the lines are filtered by, every line where left out" }
              - body: { type: "() throws -> some Result", hint: "what is logged" }
            returns: some Result
            failing: anything
            result:
              call:
                procedure: Enact.Native.record_log
                arguments: [ { ref: name }, { ref: predicate }, { ref: body } ]
        
          repeat:
            description: Runs body round after round until until holds of what a round returned, and returns it.
            access: public
            parameters:
              - timeout: { type: Double, hint: "seconds it may spend before timed_out" }
              - debounce: { type: Double?, hint: "seconds what until took must come back the same" }
              - body: { type: "() throws -> some Result", hint: "one round" }
              - until: { type: "(some Result) throws -> Bool", hint: "whether a round returned what is waited for" }
            returns: some Result
            failing: anything
            result:
              call:
                procedure: Enact.Native.repeat
                arguments: [ { ref: timeout }, { ref: debounce }, { ref: body }, { ref: until } ]
        
          sleep:
            description: Waits sec seconds. because says what the wait is for.
            access: public
            parameters:
              - sec: { type: Double, hint: "seconds to wait, not negative" }
              - because: { type: String, hint: "what the wait is for, not empty" }
            failing: [argument_refused]
            result:
              call:
                procedure: Enact.Native.sleep
                arguments: [ { ref: sec }, { ref: because } ]
        
          # Compositions: procedures over the verbs above. They call verbs, never a
          # native, so each says nothing a scenario could not say itself.
        
          displayed_text:
            description: The text a snapshot shows. A field shows its value, a heading or a text its label, or its value where its label is empty, and anything else its label; a snapshot showing neither shows the empty text.
            access: public
            const: true
            isolated: true
            parameters:
              - of: { type: "Enact.Snapshot", hint: "the element, from a look" }
            returns: String
            body:
              - let: label
                value:
                  call:
                    procedure: Standard.Optional.unwrapped
                    arguments: [ { ref: of.label }, { closure: { const: true, isolated: true, returns: String, body: [ { value: { return: "" } } ] } } ]
              - var: shown
                type: "String?"
                value: { ref: label }
              - value:
                  switch:
                    of: { ref: of.role }
                    cases:
                      field: { then: [ { set: shown, value: { ref: of.value } } ] }
                      secureField: { then: [ { set: shown, value: { ref: of.value } } ] }
                      heading: { then: [ { value: { cases: [ { when: { of: { ref: label }, is: "" }, then: [ { set: shown, value: { ref: of.value } } ] } ] } } ] }
                      text: { then: [ { value: { cases: [ { when: { of: { ref: label }, is: "" }, then: [ { set: shown, value: { ref: of.value } } ] } ] } } ] }
                    default: []
            result:
              call:
                procedure: Standard.Optional.unwrapped
                arguments: [ { ref: shown }, { closure: { const: true, isolated: true, returns: String, body: [ { value: { return: "" } } ] } } ]
        
          paste_text:
            description: Puts text where the focus is by pasting it, for text no key types, or typed faster than key by key. What was on the pasteboard is replaced.
            access: public
            parameters:
              - text: String
            failing: [device_refused, argument_refused]
            body:
              - value: { call: { procedure: set_pasteboard, arguments: { text: { ref: text } } } }
              - value: { call: { procedure: press_key, arguments: { key: v, modifiers: [ { case: command } ] } } }
        
          clear_text:
            description: Presses command-A, then delete once, where the focus is, the keys leaving the software keyboard up. In a field where command-A selects all, its text is emptied; in one that keeps command-A from selecting, only the character before the caret is deleted. Whether the field is empty is read from a look.
            access: public
            failing: [device_refused, argument_refused]
            body:
              - value: { call: { procedure: press_key, arguments: { key: a, modifiers: [ { case: command } ] } } }
              - value: { call: { procedure: press_key, arguments: { key: delete } } }
        
          wait_for:
            description: Looks until an element that where holds of is on the screen and stays put, and returns the first in reading order.
            access: public
            parameters:
              - where: { type: "const isolated (Enact.Snapshot) -> Bool", hint: "whether an element is the one waited for" }
              - timeout: { type: Double, default: 10, hint: "seconds it may look before timed_out" }
              - debounce: { type: Double, default: 0.5, hint: "seconds what was found must come back the same, so it is not caught moving" }
            returns: Enact.Snapshot
            failing: anything
            body:
              - let: found
                value:
                  call:
                    procedure: repeat
                    arguments:
                      timeout: { ref: timeout }
                      debounce: { ref: debounce }
                      body:
                        closure:
                          returns: "Array<Enact.Snapshot>"
                          body:
                            - let: seen
                              value: { call: { procedure: look } }
                          result: { of: { ref: seen.elements }, filter: { ref: where } }
                      until: { closure: { parameters: [ held: "Array<Enact.Snapshot>" ], result: { of: { count: { ref: held } }, greater_than: 0 } } }
            result: { ref: "found[0]" }
        
          scroll_to:
            description: Drags inside a snapshot until an element that where holds of is shown whole in it and stays put, and returns the first in reading order. While the tree holds none inside on, or only ones with no width or no height, as one off the screen can be given, each round drags in direction; once it holds one that has both, on the screen or off it, each round drags that one toward the middle. on keeps its place in the tree while its content scrolls. A drag comes to rest before it lets go, so the content stops where the stroke does. An element about as large as the part shown, or larger, is never shown whole and runs to timed_out.
            access: public
            parameters:
              - where: { type: "const isolated (Enact.Snapshot) -> Bool", hint: "whether an element is the one scrolled to" }
              - on: { type: "Enact.Snapshot", hint: "what to drag in, such as a list, from a look" }
              - direction: { type: Enact.Direction, hint: "the way the content moves, up to bring what is below into view" }
              - timeout: { type: Double, default: 30, hint: "seconds it may scroll before timed_out" }
              - debounce: { type: Double, default: 0.5, hint: "seconds what was found must come back the same, so it is not caught moving" }
            returns: Enact.Snapshot
            failing: anything
            body:
              - let: found
                value:
                  call:
                    procedure: repeat
                    arguments:
                      timeout: { ref: timeout }
                      debounce: { ref: debounce }
                      body:
                        closure:
                          returns: "Array<Enact.Snapshot>"
                          body:
                            - let: seen
                              value: { call: { procedure: look } }
                            - let: matched
                              value: { call: { procedure: within, arguments: { elements: { of: { ref: seen.elements }, filter: { ref: where } }, in: { ref: on } } } }
                            - let: placed
                              value: { of: { ref: matched }, filter: { closure: { parameters: [ one: Enact.Snapshot ], result: { all_of: [ { of: { ref: one.frame.width }, greater_than: 0.0 }, { of: { ref: one.frame.height }, greater_than: 0.0 } ] } } } }
                            - let: whole
                              value: { call: { procedure: fully_visible, arguments: { elements: { ref: placed }, in: { ref: on }, screen: { ref: seen } } } }
                            - value:
                                cases:
                                  - when: { of: { count: { ref: whole } }, greater_than: 0 }
                                    then: []
                                  - when: { of: { count: { ref: placed } }, is: 0 }
                                    then:
                                      - value: { call: { procedure: drag_on, arguments: { on: { ref: on }, direction: { ref: direction } } } }
                                  - else:
                                      - value: { call: { procedure: drag_toward, arguments: { on: { ref: on }, element: { ref: "placed[0]" } } } }
                          result: { ref: whole }
                      until: { closure: { parameters: [ held: "Array<Enact.Snapshot>" ], result: { of: { count: { ref: held } }, greater_than: 0 } } }
            result: { ref: "found[0]" }
          wait_for_in:
            description: Looks at a window of a Mac until an element that where holds of is in it and stays put, and returns the first in reading order.
            access: public
            parameters:
              - window: { type: "Enact.Window", hint: "from windows" }
              - where: { type: "const isolated (Enact.Snapshot) -> Bool", hint: "whether an element is the one waited for" }
              - timeout: { type: Double, default: 10, hint: "seconds it may look before timed_out" }
              - debounce: { type: Double, default: 0.5, hint: "seconds what was found must come back the same, so it is not caught moving" }
            returns: Enact.Snapshot
            failing: anything
            body:
              - let: found
                value:
                  call:
                    procedure: repeat
                    arguments:
                      timeout: { ref: timeout }
                      debounce: { ref: debounce }
                      body:
                        closure:
                          returns: "Array<Enact.Snapshot>"
                          body:
                            - let: seen
                              value: { call: { procedure: look_at, arguments: { window: { ref: window } } } }
                          result: { of: { ref: seen.elements }, filter: { ref: where } }
                      until: { closure: { parameters: [ held: "Array<Enact.Snapshot>" ], result: { of: { count: { ref: held } }, greater_than: 0 } } }
            result: { ref: "found[0]" }
        
          # How far the wheel is turned along one way to move an element to the middle of the
          # part shown: none where it already lies inside the part or is as long as it, and no
          # further than a stroke of drag_on reaches.
          wheel_toward:
            const: true
            isolated: true
            parameters: [ start: Double, length: Double, shown_start: Double, shown_length: Double ]
            returns: Int
            body:
              - let: reach
                value: { of: { ref: shown_length }, times: 0.6 }
              - let: past
                value: { of: { of: { ref: start }, plus: { of: { ref: length }, divided_by: 2.0 } }, minus: { of: { ref: shown_start }, plus: { of: { ref: shown_length }, divided_by: 2.0 } } }
              - value:
                  cases:
                    - when: { not: { of: { ref: shown_length }, greater_than: { ref: length } } }
                      then: [ { value: { return: 0 } } ]
                    - when:
                        all_of:
                          - { not: { of: { ref: shown_start }, greater_than: { ref: start } } }
                          - { not: { of: { of: { ref: start }, plus: { ref: length } }, greater_than: { of: { ref: shown_start }, plus: { ref: shown_length } } } }
                      then: [ { value: { return: 0 } } ]
            result: { rounded: { of: { of: { ref: past }, max: { of: 0.0, minus: { ref: reach } } }, min: { ref: reach } } }
        
          scroll_to_in:
            description: Turns the wheel over a snapshot in the window of a Mac it was read in until an element that where holds of is shown whole in it and stays put, and returns the first in reading order. While the tree holds none inside on, or only ones with no width or no height, each round scrolls so the content moves in direction; once it holds one that has both, each round scrolls that one toward the middle. on keeps its place in the tree while its content scrolls. An element about as large as the part shown, or larger, is never shown whole and runs to timed_out. An on read in no window, or that the window shows nothing of, is reference_unfit.
            access: public
            parameters:
              - where: { type: "const isolated (Enact.Snapshot) -> Bool", hint: "whether an element is the one scrolled to" }
              - on: { type: "Enact.Snapshot", hint: "what to scroll, such as a list, from a look_at" }
              - direction: { type: Enact.Direction, hint: "the way the content moves, up to bring what is below into view" }
              - timeout: { type: Double, default: 30, hint: "seconds it may scroll before timed_out" }
              - debounce: { type: Double, default: 0.5, hint: "seconds what was found must come back the same, so it is not caught moving" }
            returns: Enact.Snapshot
            failing: anything
            body:
              # scroll_by refuses an on read in no window, so nothing after it runs.
              - let: window
                value:
                  unwrap:
                    of: { ref: on.window }
                    else:
                      - value: { call: { procedure: scroll_by, arguments: { on: { ref: on }, x: 0, y: 1 } } }
                      - value: { call: { procedure: Standard.Control.abort, arguments: { message: "scroll_to_in was given an on read in no window" } } }
              - let: found
                value:
                  call:
                    procedure: repeat
                    arguments:
                      timeout: { ref: timeout }
                      debounce: { ref: debounce }
                      body:
                        closure:
                          returns: "Array<Enact.Snapshot>"
                          body:
                            - let: seen
                              value: { call: { procedure: look_at, arguments: { window: { ref: window } } } }
                            - let: matched
                              value: { call: { procedure: within, arguments: { elements: { of: { ref: seen.elements }, filter: { ref: where } }, in: { ref: on } } } }
                            - let: placed
                              value: { of: { ref: matched }, filter: { closure: { parameters: [ one: Enact.Snapshot ], result: { all_of: [ { of: { ref: one.frame.width }, greater_than: 0.0 }, { of: { ref: one.frame.height }, greater_than: 0.0 } ] } } } }
                            - let: whole
                              value: { call: { procedure: fully_visible, arguments: { elements: { ref: placed }, in: { ref: on }, screen: { ref: seen } } } }
                            - value:
                                cases:
                                  - when: { of: { count: { ref: whole } }, is: 0 }
                                    then:
                                      - let: left
                                        value: { of: { ref: on.frame.x }, max: 0.0 }
                                      - let: top
                                        value: { of: { ref: on.frame.y }, max: 0.0 }
                                      - let: width
                                        value: { of: { of: { of: { ref: on.frame.x }, plus: { ref: on.frame.width } }, min: { ref: seen.width } }, minus: { ref: left } }
                                      - let: height
                                        value: { of: { of: { of: { ref: on.frame.y }, plus: { ref: on.frame.height } }, min: { ref: seen.height } }, minus: { ref: top } }
                                      - var: x
                                        value: 0
                                      - var: y
                                        value: 0
                                      - value:
                                          cases:
                                            - when: { of: { count: { ref: placed } }, greater_than: 0 }
                                              then:
                                                - set: x
                                                  value: { call: { procedure: wheel_toward, arguments: { start: { ref: "placed[0].frame.x" }, length: { ref: "placed[0].frame.width" }, shown_start: { ref: left }, shown_length: { ref: width } } } }
                                                - set: y
                                                  value: { call: { procedure: wheel_toward, arguments: { start: { ref: "placed[0].frame.y" }, length: { ref: "placed[0].frame.height" }, shown_start: { ref: top }, shown_length: { ref: height } } } }
                                            - else:
                                                - value:
                                                    switch:
                                                      of: { ref: direction }
                                                      cases:
                                                        up: { then: [ { set: y, value: { rounded: { of: { ref: height }, times: 0.6 } } } ] }
                                                        down: { then: [ { set: y, value: { rounded: { of: { ref: height }, times: -0.6 } } } ] }
                                                        left: { then: [ { set: x, value: { rounded: { of: { ref: width }, times: 0.6 } } } ] }
                                                        right: { then: [ { set: x, value: { rounded: { of: { ref: width }, times: -0.6 } } } ] }
                                      # A wheel turned by nothing is refused. An on the window shows nothing of
                                      # is still handed to scroll_by, which refuses it.
                                      - value:
                                          cases:
                                            - when:
                                                any_of:
                                                  - { of: { ref: x }, is_not: 0 }
                                                  - { of: { ref: y }, is_not: 0 }
                                                  - { not: { of: { ref: width }, greater_than: 0.0 } }
                                                  - { not: { of: { ref: height }, greater_than: 0.0 } }
                                              then:
                                                - value: { call: { procedure: scroll_by, arguments: { on: { ref: on }, x: { ref: x }, y: { ref: y } } } }
                          result: { ref: whole }
                      until: { closure: { parameters: [ held: "Array<Enact.Snapshot>" ], result: { of: { count: { ref: held } }, greater_than: 0 } } }
            result: { ref: "found[0]" }
        """
    
    /// `lib/Enact.interface.warpt`
    static let types = """
        (interface "0.1")
        
        (enum Enact.AppState
          (case background)
          (case foreground)
          (case notRunning))
        
        (enum Enact.Appearance
          (case dark)
          (case light))
        
        (enum Enact.BatteryState
          (case charged)
          (case charging)
          (case discharging))
        
        (enum Enact.BiometricOutcome
          (case match)
          (case noMatch))
        
        (enum Enact.Button
          (case applePay)
          (case home)
          (case lock)
          (case side)
          (case siri))
        
        (enum Enact.CellularMode
          (case active)
          (case failed)
          (case notSupported)
          (case searching))
        
        (enum Enact.ContentSize
          (case accessibilityExtraExtraExtraLarge)
          (case accessibilityExtraExtraLarge)
          (case accessibilityExtraLarge)
          (case accessibilityLarge)
          (case accessibilityMedium)
          (case extraExtraExtraLarge)
          (case extraExtraLarge)
          (case extraLarge)
          (case extraSmall)
          (case large)
          (case medium)
          (case small))
        
        (enum Enact.Contrast
          (case increased)
          (case standard))
        
        (struct Enact.Coordinate
          (field lat Double)
          (field lon Double))
        
        (enum Enact.DataNetwork
          (case fiveG)
          (case fiveGPlus)
          (case fiveGUltraCapacity)
          (case fiveGUltraWideband)
          (case fourG)
          (case hide)
          (case lte)
          (case lteAdvanced)
          (case ltePlus)
          (case threeG)
          (case wifi))
        
        (enum Enact.Direction
          (case down)
          (case left)
          (case right)
          (case up))
        
        (struct Enact.Frame
          (field height Double)
          (field width Double)
          (field x Double)
          (field y Double))
        
        (enum Enact.GestureStep
          (case move
            (field duration Double)
            (field to Enact.Point))
          (case rest
            (field duration Double)))
        
        (struct Enact.MenuItem
          (field enabled Bool)
          (field mark (optional String))
          (field path (array String)))
        
        (enum Enact.Modifier
          (case command)
          (case control)
          (case option)
          (case shift))
        
        (struct Enact.Point
          (field x Double)
          (field y Double))
        
        (enum Enact.Orientation
          (case landscapeLeft)
          (case landscapeRight)
          (case portrait)
          (case portraitUpsideDown))
        
        (enum Enact.PointerButton
          (case left)
          (case middle)
          (case right))
        
        (enum Enact.PrivacyDecision
          (case grant)
          (case reset)
          (case revoke))
        
        (enum Enact.PrivacyService
          (case all)
          (case calendar)
          (case camera)
          (case contacts)
          (case contactsLimited)
          (case location)
          (case locationAlways)
          (case mediaLibrary)
          (case microphone)
          (case motion)
          (case photos)
          (case photosAdd)
          (case reminders)
          (case siri))
        
        (enum Enact.Role
          (case alert)
          (case bar)
          (case button)
          (case container)
          (case field)
          (case heading)
          (case image)
          (case key)
          (case link)
          (case map)
          (case picker)
          (case progress)
          (case scrollBar)
          (case secureField)
          (case separator)
          (case slider)
          (case stepper)
          (case text)
          (case thumb)
          (case toggle)
          (case unknown)
          (case web))
        
        (struct Enact.Screen
          (field elements (array Enact.Snapshot))
          (field height Double)
          (field width Double)
          (field window (optional Enact.Window)))
        
        (struct Enact.Snapshot
          (field actions (array String))
          (field enabled Bool)
          (field expanded (optional Bool))
          (field frame Enact.Frame)
          (field help (optional String))
          (field id (optional String))
          (field index_path (array Int))
          (field label (optional String))
          (field mark (optional String))
          (field placeholder (optional String))
          (field role Enact.Role)
          (field selected (optional Bool))
          (field track (optional Enact.Frame))
          (field value (optional String))
          (field window (optional Enact.Window)))
        
        (struct Enact.Stroke
          (field from Enact.Point)
          (field to Enact.Point))
        
        (enum Enact.WifiMode
          (case active)
          (case failed)
          (case searching))
        
        (struct Enact.Window
          (field bundle_id (optional String))
          (field frame Enact.Frame)
          (field key_window Bool)
          (field minimized Bool)
          (field number Int)
          (field shown Bool)
          (field title (optional String)))
        """
    
    /// `lib/Native.interface.warpt`
    static let natives = """
        (interface "0.1")
        
        (import Enact.AppState)
        (import Enact.Appearance)
        (import Enact.BatteryState)
        (import Enact.BiometricOutcome)
        (import Enact.Button)
        (import Enact.CellularMode)
        (import Enact.ContentSize)
        (import Enact.Contrast)
        (import Enact.Coordinate)
        (import Enact.DataNetwork)
        (import Enact.Direction)
        (import Enact.Frame)
        (import Enact.GestureStep)
        (import Enact.MenuItem)
        (import Enact.Modifier)
        (import Enact.Orientation)
        (import Enact.Point)
        (import Enact.PointerButton)
        (import Enact.PrivacyDecision)
        (import Enact.PrivacyService)
        (import Enact.Screen)
        (import Enact.Snapshot)
        (import Enact.Stroke)
        (import Enact.WifiMode)
        (import Enact.Window)
        
        (procedure Enact.Native.activate_app
          (parameter bundle_id (type String))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.add_certificate
          (parameter path (type String))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.add_media
          (parameter paths (type (array String)))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.add_root_certificate
          (parameter path (type String))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.app_state
          (parameter bundle_id (type String))
          (returns Enact.AppState)
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.choose_menu
          (parameter bundle_id (type String))
          (parameter path (type (array String)))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.clear_location
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.clear_status_bar
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.click
          (parameter on (type Enact.Snapshot))
          (parameter at (type (optional Enact.Point)))
          (parameter modifiers (type (array Enact.Modifier)))
          (failing argument_refused device_refused reference_unfit))
        
        (procedure Enact.Native.connect_hardware_keyboard
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.disable_app_accessibility
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.disconnect_hardware_keyboard
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.double_click
          (parameter on (type Enact.Snapshot))
          (parameter at (type (optional Enact.Point)))
          (parameter modifiers (type (array Enact.Modifier)))
          (failing argument_refused device_refused reference_unfit))
        
        (procedure Enact.Native.drag
          (parameter from (type Enact.Point))
          (parameter to (type Enact.Point))
          (parameter duration (type Double))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.drag_on
          (parameter on (type Enact.Snapshot))
          (parameter direction (type Enact.Direction))
          (parameter duration (type Double))
          (failing argument_refused device_refused reference_unfit))
        
        (procedure Enact.Native.drag_path
          (parameter points (type (array Enact.Point)))
          (parameter duration (type Double))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.drag_pointer
          (parameter window (type Enact.Window))
          (parameter points (type (array Enact.Point)))
          (parameter duration (type Double))
          (parameter button (type Enact.PointerButton))
          (parameter modifiers (type (array Enact.Modifier)))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.drag_toward
          (parameter on (type Enact.Snapshot))
          (parameter element (type Enact.Snapshot))
          (failing argument_refused device_refused reference_unfit))
        
        (procedure Enact.Native.element_at
          (parameter at (type Enact.Point))
          (returns (optional Enact.Snapshot))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.element_in
          (parameter window (type Enact.Window))
          (parameter at (type Enact.Point))
          (returns (optional Enact.Snapshot))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.enable_app_accessibility
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.fold
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.fully_visible
          (const)
          (isolated)
          (parameter elements (type (array Enact.Snapshot)))
          (parameter in (type Enact.Snapshot))
          (parameter screen (type Enact.Screen))
          (returns (array Enact.Snapshot)))
        
        (procedure Enact.Native.gesture
          (parameter from (type Enact.Point))
          (parameter steps (type (array Enact.GestureStep)))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.hinge_angle
          (returns Double)
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.in_area
          (const)
          (isolated)
          (parameter elements (type (array Enact.Snapshot)))
          (parameter area (type Enact.Frame))
          (parameter screen (type Enact.Screen))
          (returns (array Enact.Snapshot))
          (failing argument_refused))
        
        (procedure Enact.Native.insert_text
          (parameter window (type Enact.Window))
          (parameter text (type String))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.install_app
          (parameter path (type String))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.is_app_accessibility_enabled
          (returns Bool)
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.launch_app
          (parameter bundle_id (type String))
          (parameter args (type (array String)))
          (parameter locale (type (optional String)))
          (parameter language (type (optional String)))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.long_press
          (parameter on (type Enact.Snapshot))
          (parameter at (type (optional Enact.Point)))
          (parameter duration (type Double))
          (failing argument_refused device_refused reference_unfit))
        
        (procedure Enact.Native.long_press_button
          (parameter button (type Enact.Button))
          (parameter duration (type Double))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.look
          (returns Enact.Screen)
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.look_at
          (parameter window (type Enact.Window))
          (returns Enact.Screen)
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.menu_items
          (parameter bundle_id (type String))
          (returns (array Enact.MenuItem))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.move_slider
          (parameter on (type Enact.Snapshot))
          (parameter value (type Double))
          (failing argument_refused device_refused reference_unfit))
        
        (procedure Enact.Native.nearest
          (const)
          (isolated)
          (parameter elements (type (array Enact.Snapshot)))
          (parameter to (type Enact.Point))
          (parameter screen (type Enact.Screen))
          (returns (array Enact.Snapshot))
          (failing argument_refused))
        
        (procedure Enact.Native.open_url
          (parameter url (type String))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.perform_action
          (parameter on (type Enact.Snapshot))
          (parameter action (type String))
          (failing argument_refused device_refused reference_unfit))
        
        (procedure Enact.Native.pinch
          (parameter on (type Enact.Snapshot))
          (parameter scale (type Double))
          (parameter duration (type Double))
          (failing argument_refused device_refused reference_unfit))
        
        (procedure Enact.Native.pointer_gesture
          (parameter window (type Enact.Window))
          (parameter from (type Enact.Point))
          (parameter steps (type (array Enact.GestureStep)))
          (parameter button (type Enact.PointerButton))
          (parameter modifiers (type (array Enact.Modifier)))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.press_button
          (parameter button (type Enact.Button))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.press_key
          (parameter key (type String))
          (parameter modifiers (type (array Enact.Modifier)))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.press_key_in
          (parameter window (type Enact.Window))
          (parameter key (type String))
          (parameter modifiers (type (array Enact.Modifier)))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.push_notification
          (parameter bundle_id (type String))
          (parameter payload (type (dictionary String Any)))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.read_pasteboard
          (returns String)
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.record
          (parameter name (type (optional String)))
          (parameter body (type (procedure (parameters) (failing (anything)) (returns (some Result)))))
          (returns (some Result))
          (failing (anything)))
        
        (procedure Enact.Native.record_log
          (parameter name (type (optional String)))
          (parameter predicate (type (optional String)))
          (parameter body (type (procedure (parameters) (failing (anything)) (returns (some Result)))))
          (returns (some Result))
          (failing (anything)))
        
        (procedure Enact.Native.record_of
          (parameter window (type Enact.Window))
          (parameter name (type (optional String)))
          (parameter body (type (procedure (parameters) (failing (anything)) (returns (some Result)))))
          (returns (some Result))
          (failing (anything)))
        
        (procedure Enact.Native.repeat
          (parameter timeout (type Double))
          (parameter debounce (type (optional Double)))
          (parameter body (type (procedure (parameters) (failing (anything)) (returns (some Result)))))
          (parameter until (type (procedure (parameters (some Result)) (failing (anything)) (returns Bool))))
          (returns (some Result))
          (failing (anything)))
        
        (procedure Enact.Native.reset_keychain
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.reset_privacy
          (parameter service (type (array Enact.PrivacyService)))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.respond_biometric
          (parameter outcome (type Enact.BiometricOutcome))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.right_click
          (parameter on (type Enact.Snapshot))
          (parameter at (type (optional Enact.Point)))
          (parameter modifiers (type (array Enact.Modifier)))
          (failing argument_refused device_refused reference_unfit))
        
        (procedure Enact.Native.screenshot
          (parameter name (type (optional String)))
          (returns String)
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.screenshot_of
          (parameter window (type Enact.Window))
          (parameter name (type (optional String)))
          (returns String)
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.scroll_by
          (parameter on (type Enact.Snapshot))
          (parameter at (type (optional Enact.Point)))
          (parameter x (type Int))
          (parameter y (type Int))
          (parameter modifiers (type (array Enact.Modifier)))
          (failing argument_refused device_refused reference_unfit))
        
        (procedure Enact.Native.set_appearance
          (parameter value (type Enact.Appearance))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.set_content_size
          (parameter value (type Enact.ContentSize))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.set_contrast
          (parameter value (type Enact.Contrast))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.set_hinge_angle
          (parameter degrees (type Double))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.set_keyboard_language
          (parameter language (type String))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.set_location
          (parameter lat (type Double))
          (parameter lon (type Double))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.set_location_route
          (parameter route (type String))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.set_location_waypoints
          (parameter waypoints (type (array Enact.Coordinate)))
          (parameter speed (type (optional Double)))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.set_orientation
          (parameter value (type Enact.Orientation))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.set_pasteboard
          (parameter text (type String))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.set_privacy
          (parameter action (type Enact.PrivacyDecision))
          (parameter service (type (array Enact.PrivacyService)))
          (parameter bundle_id (type String))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.set_status_bar
          (parameter time (type (optional String)))
          (parameter data_network (type (optional Enact.DataNetwork)))
          (parameter wifi_mode (type (optional Enact.WifiMode)))
          (parameter wifi_bars (type (optional Int)))
          (parameter cellular_mode (type (optional Enact.CellularMode)))
          (parameter cellular_bars (type (optional Int)))
          (parameter operator_name (type (optional String)))
          (parameter battery_state (type (optional Enact.BatteryState)))
          (parameter battery_level (type (optional Int)))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.sleep
          (parameter sec (type Double))
          (parameter because (type String))
          (failing argument_refused))
        
        (procedure Enact.Native.swipe
          (parameter direction (type Enact.Direction))
          (parameter duration (type Double))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.swipe_between
          (parameter from (type Enact.Point))
          (parameter to (type Enact.Point))
          (parameter duration (type Double))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.swipe_on
          (parameter on (type Enact.Snapshot))
          (parameter direction (type Enact.Direction))
          (parameter duration (type Double))
          (failing argument_refused device_refused reference_unfit))
        
        (procedure Enact.Native.tap
          (parameter on (type Enact.Snapshot))
          (parameter at (type (optional Enact.Point)))
          (failing argument_refused device_refused reference_unfit))
        
        (procedure Enact.Native.tap_point
          (parameter at (type Enact.Point))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.terminate_app
          (parameter bundle_id (type String))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.two_finger_drag
          (parameter first (type Enact.Stroke))
          (parameter second (type Enact.Stroke))
          (parameter duration (type Double))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.type_text
          (parameter text (type String))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.unfold
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.uninstall_app
          (parameter bundle_id (type String))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.windows
          (parameter bundle_id (type (optional String)))
          (returns (array Enact.Window))
          (failing argument_refused device_refused))
        
        (procedure Enact.Native.within
          (const)
          (isolated)
          (parameter elements (type (array Enact.Snapshot)))
          (parameter in (type Enact.Snapshot))
          (returns (array Enact.Snapshot)))
        """
}
