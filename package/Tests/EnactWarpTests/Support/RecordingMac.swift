//
//  RecordingMac.swift
//  EnactWarpTests
//
//  Created by JSilver on 12/25/26.
//

@testable import Digit
import Foundation

/// A Mac that performs every operation by writing it down. Its one window is 400 by 800 and
/// holds the elements it was given. Given what the window held before those, each read of the
/// whole tree takes the next.
final class RecordingMac: DeviceBackend, @unchecked Sendable {
    // MARK: - Property
    static let window = Window(
        number: 7,
        bundleID: "com.example.notes",
        title: "Notes",
        frame: Element.Frame(x: 100, y: 50, width: 400, height: 800),
        isMinimized: false,
        isShown: true,
        isKeyWindow: false
    )
    
    private static let minimized = Window(
        number: 9,
        bundleID: nil,
        title: nil,
        frame: window.frame,
        isMinimized: true,
        isShown: false,
        isKeyWindow: true
    )
    
    let info = DeviceInfo(kind: .mac, udid: "udid-mac", name: "stub", osVersion: "macOS 27.2", state: .booted)
    let elements: [Element]
    /// Whether a video of its window is ended by the device.
    var isWindowClosing = false
    
    var performed: [any Operator] { lock.withLock { written } }
    
    /// The windows each read was of.
    var read: [Int?] { lock.withLock { looked } }
    
    var dispatchTable: DispatchTable {
        DispatchTable([
            .perform { [self] (operation: ClickOperator) in record(operation) },
            .perform { [self] (operation: DragPointerOperator) in record(operation) },
            .perform { [self] (operation: ScrollOperator) in record(operation) },
            .perform { [self] (operation: PressKeyOperator) in record(operation) },
            .perform { [self] (operation: InsertTextOperator) in record(operation) },
            .perform { [self] (operation: PerformActionOperator) in record(operation) },
            .perform { [self] (operation: ChooseMenuOperator) in record(operation) },
            .perform { [self] (operation: ListMenuOperator) in
                record(operation)
                
                return [
                    MenuItem(path: ["File", "New"], isEnabled: true, mark: nil),
                    MenuItem(path: ["File", "Export", "PDF…"], isEnabled: false, mark: "✓")
                ]
            },
            .perform { [self] (operation: ListWindowsOperator) in
                record(operation)
                
                return [Self.window, Self.minimized]
            },
            .perform { [self] (operation: ScreenshotOperator) in
                record(operation)
                
                return Data("png".utf8)
            },
            .perform { [self] (operation: RecordVideoOperator) in
                record(operation)
                
                let loss = RecordingLoss()
                
                if isWindowClosing { loss.lose(.recordingFailed(reason: "the window was closed")) }
                
                return Recording(loss: { await loss.reason() }, end: { loss.end() })
            },
            .perform { [self] (operation: DescribeScreenOperator) in
                look(at: operation.window)
                
                return try Screen(width: Self.window.frame.width, height: Self.window.frame.height)
            },
            .perform { [self] (operation: DescribeUIOperator) in
                look(at: operation.window)
                
                guard let point = operation.point else {
                    return lock.withLock { earlier.isEmpty ? elements : earlier.removeFirst() }
                }
                
                return elements.last { element in
                    point.x >= element.frame.x && point.x < element.frame.x + element.frame.width
                        && point.y >= element.frame.y && point.y < element.frame.y + element.frame.height
                }.map { element in [element] } ?? []
            }
        ])
    }
    
    private let lock = NSLock()
    private var written: [any Operator] = []
    private var looked: [Int?] = []
    private var earlier: [[Element]]
    
    // MARK: - Initializer
    init(elements: [Element] = [], after earlier: [[Element]] = []) {
        self.elements = elements
        self.earlier = earlier
    }
    
    // MARK: - Public
    func supports(_: Digit.Operation) async throws -> Bool { true }
    
    // MARK: - Private
    private func record(_ operation: any Operator) {
        lock.withLock { written.append(operation) }
    }
    
    private func look(at window: Int?) {
        lock.withLock { looked.append(window) }
    }
}
