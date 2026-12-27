//
//  Element+Snapshot.swift
//  Digit
//
//  Created by JSilver on 11/13/26.
//

import FBSimulatorAX
import Foundation

extension Element {
    // MARK: - Property
    /// XCUIElementType's cases by raw value, spelled as the accessibility tree names an
    /// element's type.
    private static let types = [
        "Any", "Other", "Application", "Group", "Window", "Sheet", "Drawer", "Alert", "Dialog", "Button",
        "RadioButton", "RadioGroup", "CheckBox", "DisclosureTriangle", "PopUpButton", "ComboBox",
        "MenuButton", "ToolbarButton", "Popover", "Keyboard", "Key", "NavigationBar", "TabBar",
        "TabGroup", "Toolbar", "StatusBar", "Table", "TableRow", "TableColumn", "Outline", "OutlineRow",
        "Browser", "CollectionView", "Slider", "PageIndicator", "ProgressIndicator", "ActivityIndicator",
        "SegmentedControl", "Picker", "PickerWheel", "Switch", "Toggle", "Link", "Image", "Icon",
        "SearchField", "ScrollView", "ScrollBar", "StaticText", "TextField", "SecureTextField",
        "DatePicker", "TextView", "Menu", "MenuItem", "MenuBar", "MenuBarItem", "Map", "WebView",
        "IncrementArrow", "DecrementArrow", "Timeline", "RatingIndicator", "ValueIndicator",
        "SplitGroup", "Splitter", "RelevanceIndicator", "ColorWell", "HelpTag", "Matte", "DockItem",
        "Ruler", "RulerMarker", "Grid", "LevelIndicator", "Cell", "LayoutArea", "LayoutItem", "Handle",
        "Stepper", "Tab", "TouchBar", "StatusItem"
    ]
    
    private static let placeholder = NSSelectorFromString("placeholderValue")
    
    // MARK: - Initializer
    /// An element of the test daemon's snapshot, read the way a describe-ui element is:
    /// its role from the same traits, an empty label or identifier as none.
    init(snapshot: NSObject) {
        let type = (snapshot.value(forKey: "elementType") as? NSNumber)?.intValue
        let traits = AXExtractTraits((snapshot.value(forKey: "traits") as? NSNumber)?.uint64Value ?? 0)
        let placeholder = snapshot.responds(to: Self.placeholder) ? snapshot.value(forKey: "placeholderValue") : nil
        let frame = (snapshot.value(forKey: "frame") as? NSValue)?.rectValue
        
        self.init(
            id: Self.text(snapshot.value(forKey: "identifier")),
            label: Self.text(snapshot.value(forKey: "label")),
            value: Self.text(snapshot.value(forKey: "value")),
            role: Role(traits: traits, type: type.flatMap { type in Self.types.indices.contains(type) ? Self.types[type] : nil }),
            frame: Frame.read(
                x: frame.map { frame in Double(frame.origin.x) },
                y: frame.map { frame in Double(frame.origin.y) },
                width: frame.map { frame in Double(frame.size.width) },
                height: frame.map { frame in Double(frame.size.height) }
            ) ?? .nowhere,
            enabled: (snapshot.value(forKey: "enabled") as? NSNumber)?.boolValue ?? true,
            selected: traits.contains("Selected") ? true : nil,
            placeholder: Self.text(placeholder),
            actions: [],
            children: (snapshot.value(forKey: "children") as? [NSObject] ?? []).map(Element.init(snapshot:))
        )
    }
    
    // MARK: - Private
    private static func text(_ value: Any?) -> String? {
        let text = AccessibilityAttributeValue(value)?.text
        
        return text?.isEmpty == false ? text : nil
    }
}
