//
//  MacAccessibility.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import ApplicationServices
import Foundation

struct MacAccessibility: AccessibilityProvider {
    /// An accessibility object is a name of something in another process, and is asked of
    /// from any thread.
    private struct Reference: @unchecked Sendable {
        let element: AXUIElement
    }
    
    // MARK: - Property
    private static let attributes = [
        kAXRoleAttribute, kAXSubroleAttribute, kAXIdentifierAttribute, kAXDescriptionAttribute, kAXTitleAttribute,
        kAXValueAttribute, kAXPositionAttribute, kAXSizeAttribute, kAXEnabledAttribute, kAXChildrenAttribute
    ]
    
    private let macPrivate = MacPrivate()
    
    // MARK: - Initializer
    // MARK: - Public
    func application(_ process: Int32) throws -> AccessibilityApplication {
        let application = AXUIElementCreateApplication(process)
        let key = try value(kAXFocusedWindowAttribute, of: application)
        // While the Mac is locked an application gives itself for each window and for its own
        // child.
        let windows = (try value(kAXWindowsAttribute, of: application) as? [AXUIElement] ?? [])
            .filter { window in !CFEqual(window, application) }
        
        return AccessibilityApplication(
            windows: try windows.map { window in try self.window(window, key: key) },
            hasKeyWindow: key != nil
        )
    }
    
    func menuBar(of process: Int32) throws -> AccessibilityNode? {
        guard let menuBar = try value(kAXMenuBarAttribute, of: AXUIElementCreateApplication(process)),
            CFGetTypeID(menuBar) == AXUIElementGetTypeID()
        else {
            return nil
        }
        
        return try node(menuBar as! AXUIElement, inside: [])
    }
    
    // MARK: - Private
    private func window(_ window: AXUIElement, key: CFTypeRef?) throws -> AccessibilityWindow {
        let reference = Reference(element: window)
        
        return AccessibilityWindow(
            number: macPrivate.windowNumber(of: window),
            title: text(try value(kAXTitleAttribute, of: window)),
            frame: frame(
                position: try value(kAXPositionAttribute, of: window),
                size: try value(kAXSizeAttribute, of: window)
            ),
            isMinimized: try value(kAXMinimizedAttribute, of: window) as? Bool ?? false,
            isKey: key.map { key in CFEqual(key, window) } ?? false,
            elements: { try node(reference.element, inside: [])?.children ?? [] },
            hasSheet: {
                let children = try value(kAXChildrenAttribute, of: reference.element) as? [AXUIElement] ?? []
                
                return try children.contains { child in text(try value(kAXRoleAttribute, of: child)) == kAXSheetRole }
            }
        )
    }
    
    /// The element and everything inside it, nil for one that went away while it was read and
    /// for one that is given inside itself.
    private func node(_ element: AXUIElement, inside outer: [AXUIElement]) throws -> AccessibilityNode? {
        try Task.checkCancellation()
        
        guard !outer.contains(where: { one in CFEqual(one, element) }) else { return nil }
        
        var values: CFArray?
        let answer = AXUIElementCopyMultipleAttributeValues(
            element,
            (Self.attributes + AccessibilityState.attributes) as CFArray,
            AXCopyMultipleAttributeOptions(rawValue: 0),
            &values
        )
        
        guard answer != .invalidUIElement else { return nil }
        guard answer == .success, let read = values as? [AnyObject],
            read.count == Self.attributes.count + AccessibilityState.attributes.count
        else {
            throw refusal(answer)
        }
        
        let given = Dictionary(uniqueKeysWithValues: zip(Self.attributes, read.map(present)))
        let answers = zip(AccessibilityState.attributes, read.dropFirst(Self.attributes.count).map(present))
            .compactMap { name, answer in answer.map { answer in (name, answer) } }
        let role = text(given[kAXRoleAttribute] ?? nil)
        let state = AccessibilityState(
            Dictionary(uniqueKeysWithValues: answers),
            of: role,
            own: { names(of: element) },
            canSet: { attribute in canSet(attribute, of: element) }
        )
        let children = given[kAXChildrenAttribute] as? [AXUIElement] ?? []
        let reference = Reference(element: element)
        
        return AccessibilityNode(
            role: role,
            subrole: text(given[kAXSubroleAttribute] ?? nil),
            identifier: text(given[kAXIdentifierAttribute] ?? nil),
            title: text(given[kAXTitleAttribute] ?? nil),
            description: text(given[kAXDescriptionAttribute] ?? nil),
            value: text(given[kAXValueAttribute] ?? nil),
            frame: frame(position: given[kAXPositionAttribute] ?? nil, size: given[kAXSizeAttribute] ?? nil),
            isEnabled: (given[kAXEnabledAttribute] ?? nil) as? Bool ?? true,
            isSelected: state.isSelected,
            isExpanded: state.isExpanded,
            placeholder: text(state.placeholder),
            help: text(state.help),
            mark: text(state.mark),
            actions: actions(of: element),
            children: try children.compactMap { child in try node(child, inside: outer + [element]) },
            perform: { action in try perform(action, on: reference.element) }
        )
    }
    
    private func names(of element: AXUIElement) -> [String] {
        var names: CFArray?
        
        guard AXUIElementCopyAttributeNames(element, &names) == .success else { return [] }
        
        return names as? [String] ?? []
    }
    
    private func canSet(_ attribute: String, of element: AXUIElement) -> Bool {
        var canSet = DarwinBoolean(false)
        
        return AXUIElementIsAttributeSettable(element, attribute as CFString, &canSet) == .success && canSet.boolValue
    }
    
    private func actions(of element: AXUIElement) -> [String] {
        var names: CFArray?
        
        guard AXUIElementCopyActionNames(element, &names) == .success else { return [] }
        
        return names as? [String] ?? []
    }
    
    private func perform(_ action: String, on element: AXUIElement) throws {
        let answer = AXUIElementPerformAction(element, action as CFString)
        
        switch answer {
        case .success:
            return
        
        // What an action opens can keep the application from answering, so it may have been done.
        case .cannotComplete:
            throw DigitError.actionFailed(action, reason: "the application did not answer, and may have done it")
        
        default:
            throw DigitError.actionFailed(action, reason: "the application answered \(answer.rawValue)")
        }
    }
    
    /// Nil for what an element does not have.
    private func value(_ attribute: String, of element: AXUIElement) throws -> CFTypeRef? {
        var value: CFTypeRef?
        let answer = AXUIElementCopyAttributeValue(element, attribute as CFString, &value)
        
        switch answer {
        case .success:
            return value
        
        case .noValue, .attributeUnsupported, .invalidUIElement, .notImplemented:
            return nil
        
        default:
            throw refusal(answer)
        }
    }
    
    /// Several values read at once give an error in the place of one that is not there.
    private func present(_ value: AnyObject) -> AnyObject? {
        if CFGetTypeID(value) == CFNullGetTypeID() { return nil }
        
        guard CFGetTypeID(value) == AXValueGetTypeID() else { return value }
        
        return AXValueGetType(value as! AXValue) == .axError ? nil : value
    }
    
    /// As the text an element shows: a number as it is written, a flag as 1 or 0.
    private func text(_ value: AnyObject?) -> String? {
        switch value {
        case let text as String:
            text
        
        case let text as NSAttributedString:
            text.string
        
        case let number as NSNumber:
            number.doubleValue.isFinite ? number.stringValue : nil
        
        default:
            nil
        }
    }
    
    private func frame(position: AnyObject?, size: AnyObject?) -> Element.Frame? {
        guard let position, let size,
            CFGetTypeID(position) == AXValueGetTypeID(),
            CFGetTypeID(size) == AXValueGetTypeID()
        else {
            return nil
        }
        
        var frame = CGRect.zero
        
        guard AXValueGetValue(position as! AXValue, .cgPoint, &frame.origin),
            AXValueGetValue(size as! AXValue, .cgSize, &frame.size)
        else {
            return nil
        }
        
        return .read(
            x: frame.origin.x,
            y: frame.origin.y,
            width: frame.size.width,
            height: frame.size.height
        )
    }
    
    private func refusal(_ answer: AXError) -> DigitError {
        .unreadableOutput(of: "accessibility tree", reason: "the application answered \(answer.rawValue)")
    }
}
