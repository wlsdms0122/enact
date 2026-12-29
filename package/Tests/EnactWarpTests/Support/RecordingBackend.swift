//
//  RecordingBackend.swift
//  EnactWarpTests
//
//  Created by JSilver on 10/31/26.
//

@testable import Digit
import Foundation

/// A device that performs every operation by writing it down, or fails each
/// with the error it was given. It looks at a screen of 400 by 800 holding the
/// elements it was given, and its videos fail to close with the error given for that.
/// Given the screens before those elements, each read of the whole tree takes the next.
final class RecordingBackend: DeviceBackend, @unchecked Sendable {
    // MARK: - Property
    let info = DeviceInfo(udid: "udid-enact", name: "stub", osVersion: "iOS 26.0", state: .booted)
    let screen: Screen
    let elements: [Element]
    let failure: (any Error)?
    let closing: (any Error)?
    
    var performed: [any Operator] { lock.withLock { written } }
    
    /// Every read of the screen, its size and its elements.
    var reads: [any Operator] { lock.withLock { read } }
    
    var dispatchTable: DispatchTable {
        DispatchTable([
            .perform { [self] (operation: TapOperator) in try record(operation) },
            .perform { [self] (operation: LongPressOperator) in try record(operation) },
            .perform { [self] (operation: TypeTextOperator) in try record(operation) },
            .perform { [self] (operation: MoveSliderOperator) in try record(operation) },
            .perform { [self] (operation: PerformActionOperator) in try record(operation) },
            .perform { [self] (operation: PressKeyOperator) in try record(operation) },
            .perform { [self] (operation: PressButtonOperator) in try record(operation) },
            .perform { [self] (operation: LongPressButtonOperator) in try record(operation) },
            .perform { [self] (operation: SwipeOperator) in try record(operation) },
            .perform { [self] (operation: DragOperator) in try record(operation) },
            .perform { [self] (operation: TwoFingerDragOperator) in try record(operation) },
            .perform { [self] (operation: GestureOperator) in try record(operation) },
            .perform { [self] (operation: RespondBiometricOperator) in try record(operation) },
            .perform { [self] (operation: LaunchAppOperator) in
                try record(operation)
                
                return 1
            },
            .perform { [self] (operation: ActivateAppOperator) in
                try record(operation)
                
                return 1
            },
            .perform { [self] (operation: TerminateAppOperator) in try record(operation) },
            .perform { [self] (operation: AppStateOperator) in
                try record(operation)
                
                return .foreground
            },
            .perform { [self] (operation: UninstallAppOperator) in try record(operation) },
            .perform { [self] (operation: InstallAppOperator) in try record(operation) },
            .perform { [self] (operation: OpenURLOperator) in try record(operation) },
            .perform { [self] (operation: PushNotificationOperator) in try record(operation) },
            .perform { [self] (operation: SetAppearanceOperator) in try record(operation) },
            .perform { [self] (operation: SetContentSizeOperator) in try record(operation) },
            .perform { [self] (operation: SetContrastOperator) in try record(operation) },
            .perform { [self] (operation: SetPrivacyOperator) in try record(operation) },
            .perform { [self] (operation: SetLocationOperator) in try record(operation) },
            .perform { [self] (operation: SetStatusBarOperator) in try record(operation) },
            .perform { [self] (operation: SetOrientationOperator) in try record(operation) },
            .perform { [self] (operation: SetHingeOperator) in try record(operation) },
            .perform { [self] (operation: SetHingeAngleOperator) in try record(operation) },
            .perform { [self] (operation: HingeAngleOperator) in
                try record(operation)
                
                return try HingeAngle(degrees: 90)
            },
            .perform { [self] (operation: SetHardwareKeyboardOperator) in try record(operation) },
            .perform { [self] (operation: SetKeyboardLanguageOperator) in try record(operation) },
            .perform { [self] (operation: SetAppAccessibilityOperator) in try record(operation) },
            .perform { [self] (operation: AppAccessibilityOperator) in
                try record(operation)
                
                return .enabled
            },
            .perform { [self] (operation: AddMediaOperator) in try record(operation) },
            .perform { [self] (operation: AddCertificateOperator) in try record(operation) },
            .perform { [self] (operation: ResetKeychainOperator) in try record(operation) },
            .perform { [self] (operation: SetPasteboardOperator) in try record(operation) },
            .perform { [self] (operation: ReadPasteboardOperator) in
                try record(operation)
                
                return "on the pasteboard"
            },
            .perform { [self] (operation: ScreenshotOperator) in
                try record(operation)
                
                return Data("png".utf8)
            },
            .perform { [self] (operation: RecordVideoOperator) in
                try record(operation)
                
                return Recording { [closing] in
                    if let closing { throw closing }
                }
            },
            .perform { [self] (operation: RecordLogOperator) in
                try record(operation)
                
                return Recording { [closing] in
                    if let closing { throw closing }
                }
            },
            .perform { [self] (operation: DescribeScreenOperator) in
                lock.withLock { read.append(operation) }
                
                return screen
            },
            .perform { [self] (operation: DescribeUIOperator) in
                lock.withLock { read.append(operation) }
                
                guard let point = operation.point else {
                    return lock.withLock { earlier.isEmpty ? elements : earlier.removeFirst() }
                }
                
                return hit(at: point, in: elements).map { element in [element] } ?? []
            }
        ])
    }
    
    private let lock = NSLock()
    private var written: [any Operator] = []
    private var read: [any Operator] = []
    private var earlier: [[Element]]
    
    // MARK: - Initializer
    init(
        elements: [Element] = [],
        after earlier: [[Element]] = [],
        failure: (any Error)? = nil,
        closing: (any Error)? = nil
    ) throws {
        self.screen = try Screen(width: 400, height: 800)
        self.elements = elements
        self.earlier = earlier
        self.failure = failure
        self.closing = closing
    }
    
    // MARK: - Public
    func supports(_: Digit.Operation) async throws -> Bool { true }
    
    // MARK: - Private
    /// The innermost element whose frame holds the point, read without what it
    /// holds, as a device answers a read at a point.
    private func hit(at point: Point, in elements: [Element]) -> Element? {
        for element in elements.reversed() {
            let frame = element.frame
            
            guard (frame.x...(frame.x + frame.width)).contains(point.x),
                (frame.y...(frame.y + frame.height)).contains(point.y)
            else {
                continue
            }
            
            return hit(at: point, in: element.children) ?? Element(
                id: element.id,
                label: element.label,
                value: element.value,
                role: element.role,
                frame: element.frame,
                enabled: element.enabled,
                actions: element.actions
            )
        }
        
        return nil
    }
    
    private func record(_ operation: any Operator) throws {
        if let failure { throw failure }
        
        lock.withLock { written.append(operation) }
    }
}
