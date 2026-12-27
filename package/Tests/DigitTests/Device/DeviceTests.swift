//
//  DeviceTests.swift
//  DigitTests
//
//  Created by JSilver on 8/16/26.
//

@testable import Digit
import Foundation
import Testing

@Suite("A device runs an operation only through its backend's dispatch table")
struct DeviceTests {
    private final class BootBackend: DeviceBackend {
        // MARK: - Property
        let info = DeviceInfo(udid: "STUB", name: "stub", osVersion: "iOS 26.0", state: .shutdown)
        
        var dispatchTable: DispatchTable {
            DispatchTable(bootable ? [.perform(boot)] : [])
        }
        
        private(set) var bootCalls = 0
        
        private let bootable: Bool
        private let supporting: Bool
        
        // MARK: - Initializer
        init(bootable: Bool, supporting: Bool = true) {
            self.bootable = bootable
            self.supporting = supporting
        }
        
        // MARK: - Public
        func supports(_: Digit.Operation) async throws -> Bool { supporting }
        
        // MARK: - Private
        private func boot(_: BootOperator) { bootCalls += 1 }
    }
    
    private final class FailingBackend: DeviceBackend {
        // MARK: - Property
        let info = DeviceInfo(udid: "STUB", name: "stub", osVersion: "iOS 26.0", state: .booted)
        
        var dispatchTable: DispatchTable {
            DispatchTable([.perform(boot)])
        }
        
        private let error: any Error
        
        // MARK: - Initializer
        init(throwing error: any Error) {
            self.error = error
        }
        
        // MARK: - Public
        func supports(_: Digit.Operation) async throws -> Bool { true }
        
        // MARK: - Private
        private func boot(_: BootOperator) throws { throw error }
    }
    
    private final class NotingBackend: DeviceBackend {
        // MARK: - Property
        let info = DeviceInfo(udid: "STUB", name: "stub", osVersion: "iOS 26.0", state: .booted)
        
        private(set) var reached: Set<Digit.Operation> = []
        
        var dispatchTable: DispatchTable {
            DispatchTable([
                .perform(note as (BootOperator) -> Void),
                .perform(note as (ShutdownOperator) -> Void),
                .perform(note as (RebootOperator) -> Void),
                .perform(note as (EraseOperator) -> Void),
                .perform(note as (InstallAppOperator) -> Void),
                .perform(note as (UninstallAppOperator) -> Void),
                .perform({ (operation: LaunchAppOperator) in self.note(operation, answering: 1) }),
                .perform({ (operation: ActivateAppOperator) in self.note(operation, answering: 1) }),
                .perform(note as (TerminateAppOperator) -> Void),
                .perform({ (operation: AppStateOperator) in self.note(operation, answering: .foreground) }),
                .perform({ (operation: ListAppsOperator) in self.note(operation, answering: []) }),
                .perform({ (operation: AppContainerOperator) in self.note(operation, answering: "/tmp/app") }),
                .perform({ (operation: AppGroupsOperator) in self.note(operation, answering: [:]) }),
                .perform({ (operation: ListWindowsOperator) in self.note(operation, answering: []) }),
                .perform({ (operation: ListMenuOperator) in self.note(operation, answering: []) }),
                .perform(note as (ChooseMenuOperator) -> Void),
                .perform(note as (ClickOperator) -> Void),
                .perform(note as (DragPointerOperator) -> Void),
                .perform(note as (ScrollOperator) -> Void),
                .perform(note as (InsertTextOperator) -> Void),
                .perform(note as (PerformActionOperator) -> Void),
                .perform({ (operation: DescribeUIOperator) in self.note(operation, answering: []) }),
                .perform({ (operation: DescribeScreenOperator) in
                    self.note(operation)
                    
                    return try Screen(width: 100, height: 200)
                }),
                .perform({ (operation: ScreenshotOperator) in self.note(operation, answering: Data()) }),
                .perform({ (operation: RecordVideoOperator) in self.note(operation, answering: Recording {}) }),
                .perform({ (operation: RecordLogOperator) in self.note(operation, answering: Recording {}) }),
                .perform({ (operation: StreamVideoOperator) in self.note(operation, answering: VideoStream {}) }),
                .perform({ (operation: RecordInputOperator) in self.note(operation, answering: InputRecording(loss: { nil }, end: {})) }),
                .perform(note as (TapOperator) -> Void),
                .perform(note as (LongPressOperator) -> Void),
                .perform(note as (SwipeOperator) -> Void),
                .perform(note as (DragOperator) -> Void),
                .perform(note as (TwoFingerDragOperator) -> Void),
                .perform(note as (GestureOperator) -> Void),
                .perform(note as (TouchOperator) -> Void),
                .perform(note as (TypeTextOperator) -> Void),
                .perform(note as (PressKeyOperator) -> Void),
                .perform(note as (KeyOperator) -> Void),
                .perform(note as (ReleaseInputOperator) -> Void),
                .perform(note as (PressButtonOperator) -> Void),
                .perform(note as (LongPressButtonOperator) -> Void),
                .perform(note as (ButtonOperator) -> Void),
                .perform(note as (MoveSliderOperator) -> Void),
                .perform(note as (RespondBiometricOperator) -> Void),
                .perform(note as (SetAppearanceOperator) -> Void),
                .perform(note as (SetContentSizeOperator) -> Void),
                .perform(note as (SetContrastOperator) -> Void),
                .perform(note as (SetPrivacyOperator) -> Void),
                .perform(note as (SetLocationOperator) -> Void),
                .perform(note as (SetStatusBarOperator) -> Void),
                .perform(note as (SetOrientationOperator) -> Void),
                .perform(note as (SetHingeOperator) -> Void),
                .perform({ (operation: HingeAngleOperator) in try self.note(operation, answering: HingeAngle(degrees: 90)) }),
                .perform(note as (SetHingeAngleOperator) -> Void),
                .perform(note as (SetHardwareKeyboardOperator) -> Void),
                .perform(note as (SetKeyboardLanguageOperator) -> Void),
                .perform(note as (SetAppAccessibilityOperator) -> Void),
                .perform({ (operation: AppAccessibilityOperator) in self.note(operation, answering: .enabled) }),
                .perform(note as (AddMediaOperator) -> Void),
                .perform(note as (AddCertificateOperator) -> Void),
                .perform(note as (ResetKeychainOperator) -> Void),
                .perform(note as (OpenURLOperator) -> Void),
                .perform(note as (PushNotificationOperator) -> Void),
                .perform(note as (SetPasteboardOperator) -> Void),
                .perform({ (operation: ReadPasteboardOperator) in self.note(operation, answering: "") })
            ])
        }
        
        // MARK: - Initializer
        // MARK: - Public
        func supports(_: Digit.Operation) async throws -> Bool { true }
        
        // MARK: - Private
        private func note<O: Operator>(_: O) { reached.insert(O.operation) }
        
        private func note<O: Operator>(_ operation: O, answering answer: O.Result) -> O.Result {
            note(operation)
            
            return answer
        }
    }
    
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("an operation the backend lacks is refused before reaching it")
    func unsupportedOperationFailsLoud() async {
        // Given
        let backend = BootBackend(bootable: false)
        let sut = Device(backend: backend)
        
        // When / Then
        await #expect(throws: CapabilityError.self) {
            try await sut.run(BootOperator())
        }
        #expect(backend.bootCalls == 0)
    }
    
    @Test("a cancelled task starts no operation on the device")
    func aCancelledTaskStartsNothing() async {
        // Given
        let backend = BootBackend(bootable: true)
        let sut = Device(backend: backend)
        
        // When
        let ran = Task {
            withUnsafeCurrentTask { task in task?.cancel() }
            
            try await sut.run(BootOperator())
        }
        let result = await ran.result
        
        // Then
        guard case let .failure(error) = result, case .interrupted? = error as? DigitError else {
            Issue.record("expected interrupted, got \(result)")
            return
        }
        #expect(backend.bootCalls == 0)
    }
    
    @Test("a cancelled task still lets go of what is down")
    func aCancelledTaskReleases() async throws {
        // Given
        let backend = NotingBackend()
        let sut = Device(backend: backend)
        
        // When
        let releasing = Task {
            withUnsafeCurrentTask { task in task?.cancel() }
            
            try await sut.run(ReleaseInputOperator())
        }
        
        try await releasing.value
        
        // Then
        #expect(backend.reached == [.releaseInput])
    }
    
    @Test("what work left down is let go of however the work ends, and the work's own end is told", arguments: [false, true])
    func releasingInputFollowsTheWork(_ isCancelled: Bool) async {
        // Given
        let backend = NotingBackend()
        let sut = Device(backend: backend)
        
        // When
        let working = Task {
            try await sut.releasingInput {
                if isCancelled { withUnsafeCurrentTask { task in task?.cancel() } }
                
                try await sut.run(TapOperator(at: Point(x: 1, y: 2)))
                
                return 7
            }
        }
        let result = await working.result
        
        // Then
        #expect((try? result.get()) == (isCancelled ? nil : 7))
        #expect(backend.reached.contains(.releaseInput))
        #expect(backend.reached.contains(.tap) == !isCancelled)
    }
    
    @Test("an operation with a result is refused the same way")
    func unsupportedOperationWithResultFailsLoud() async {
        // Given
        let sut = Device(backend: BootBackend(bootable: false))
        
        // When / Then
        await #expect(throws: CapabilityError.self) {
            _ = try await sut.run(DescribeUIOperator())
        }
    }
    
    @Test("what a backend's framework throws leaves the device as a failed command")
    func aFrameworkErrorIsACommandFailure() async {
        // Given
        let thrown = NSError(domain: "com.facebook.FBControlCore", code: 3, userInfo: [
            NSLocalizedDescriptionKey: "no such process"
        ])
        let sut = Device(backend: FailingBackend(throwing: thrown))
        
        // When
        let error = await #expect(throws: DigitError.self) {
            try await sut.run(BootOperator())
        }
        
        // Then
        guard case let .commandFailed(command, message)? = error else {
            Issue.record("\(String(describing: error)) is not a failed command")
            
            return
        }
        
        #expect(command == "boot")
        #expect(message == "no such process")
    }
    
    @Test("an operation a backend finds it cannot do leaves the device as a capability error")
    func aCapabilityErrorPassesThrough() async {
        // Given
        let info = DeviceInfo(udid: "STUB", name: "stub", osVersion: "iOS 26.0", state: .booted)
        let sut = Device(backend: FailingBackend(throwing: CapabilityError(operation: .setHinge, target: info)))
        
        // When / Then
        await #expect(throws: CapabilityError.self) {
            try await sut.run(BootOperator())
        }
    }
    
    @Test("a cancellation inside a backend leaves the device as an interruption")
    func aCancellationIsAnInterruption() async {
        // Given
        let sut = Device(backend: FailingBackend(throwing: CancellationError()))
        
        // When
        let error = await #expect(throws: DigitError.self) {
            try await sut.run(BootOperator())
        }
        
        // Then
        guard case .interrupted? = error else {
            Issue.record("\(String(describing: error)) is not an interruption")
            
            return
        }
    }
    
    @Test("a DigitError a backend throws leaves the device as it is")
    func aDigitErrorPassesThrough() async {
        // Given
        let sut = Device(backend: FailingBackend(throwing: DigitError.deviceBusy(udid: "STUB")))
        
        // When
        let error = await #expect(throws: DigitError.self) {
            try await sut.run(BootOperator())
        }
        
        // Then
        guard case .deviceBusy("STUB")? = error else {
            Issue.record("\(String(describing: error)) is not the error thrown")
            
            return
        }
    }
    
    @Test("an operation the backend has reaches its implementation once")
    func supportedOperationReachesBackend() async throws {
        // Given
        let backend = BootBackend(bootable: true)
        let sut = Device(backend: backend)
        
        // When
        try await sut.run(BootOperator())
        
        // Then
        #expect(backend.bootCalls == 1)
    }
    
    @Test("capabilities are the operations of the dispatch table the device can do", arguments: [true, false])
    func capabilityIsWhatTheDeviceCanDo(_ canBoot: Bool) async throws {
        // Given
        let sut = Device(backend: BootBackend(bootable: true, supporting: canBoot))
        
        // When / Then
        #expect(try await sut.capabilities() == (canBoot ? [.boot] : []))
        #expect(try await sut.supports(.boot) == canBoot)
        #expect(try await sut.supports(.tap) == false)
    }
    
    @Test("every operation reaches the implementation written for it")
    func everyOperationReachesItsImplementation() async throws {
        // Given
        let directory = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
            .appendingPathComponent("digit-device-test-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        
        let backend = NotingBackend()
        let sut = Device(backend: backend, lock: DeviceLock(directory: directory))
        let line = try Stroke(start: Point(x: 0, y: 0), end: Point(x: 1, y: 1), duration: 0.3)
        
        // When
        try await sut.run(BootOperator())
        try await sut.run(ShutdownOperator())
        try await sut.run(RebootOperator())
        try await sut.run(EraseOperator())
        try await sut.run(InstallAppOperator(path: "/etc/hosts"))
        try await sut.run(UninstallAppOperator(bundleID: "com.example"))
        _ = try await sut.run(LaunchAppOperator(bundleID: "com.example"))
        _ = try await sut.run(ActivateAppOperator(bundleID: "com.example"))
        try await sut.run(TerminateAppOperator(bundleID: "com.example"))
        _ = try await sut.run(AppStateOperator(bundleID: "com.example"))
        _ = try await sut.run(ListAppsOperator())
        _ = try await sut.run(AppContainerOperator(bundleID: "com.example"))
        _ = try await sut.run(AppGroupsOperator(bundleID: "com.example"))
        _ = try await sut.run(ListWindowsOperator())
        _ = try await sut.run(ListMenuOperator(bundleID: "com.example"))
        try await sut.run(ChooseMenuOperator(bundleID: "com.example", path: ["File"]))
        try await sut.run(ClickOperator(window: 1, at: line.start))
        try await sut.run(DragPointerOperator(window: 1, from: line.start, steps: [.move(to: line.end, duration: 0.5)]))
        try await sut.run(ScrollOperator(window: 1, at: line.start, dx: 0, dy: 1))
        try await sut.run(InsertTextOperator(window: 1, "a"))
        try await sut.run(PerformActionOperator(window: 1, at: line.start, action: "press"))
        _ = try await sut.run(DescribeUIOperator())
        _ = try await sut.run(DescribeScreenOperator())
        _ = try await sut.run(ScreenshotOperator())
        _ = try await sut.recordVideo(to: "/tmp/out.mp4") {}
        _ = try await sut.recordLog(to: "/tmp/out.log", matching: nil) {}
        _ = try await sut.run(try StreamVideoOperator { _ in })
        _ = try await sut.run(RecordInputOperator { _ in })
        try await sut.run(TapOperator(at: Point(x: 1, y: 2)))
        try await sut.run(try LongPressOperator(at: Point(x: 1, y: 2), duration: 0.5))
        try await sut.run(SwipeOperator(line))
        try await sut.run(DragOperator(line))
        try await sut.run(
            try TwoFingerDragOperator(
                FingerPath(start: line.start, end: line.end),
                FingerPath(start: Point(x: 5, y: 5), end: Point(x: 6, y: 6)),
                duration: 0.5
            )
        )
        try await sut.run(try GestureOperator(from: line.start, steps: [.move(to: line.end, duration: 0.5)]))
        try await sut.run(TouchOperator(.down, at: Point(x: 1, y: 2)))
        try await sut.run(try TypeTextOperator("a"))
        try await sut.run(PressKeyOperator(press: try #require(KeyPress(code: 4))))
        try await sut.run(try KeyOperator(.down, named: "a"))
        try await sut.run(ReleaseInputOperator())
        try await sut.run(PressButtonOperator(.home))
        try await sut.run(try LongPressButtonOperator(.home, duration: 1))
        try await sut.run(ButtonOperator(.down, .home))
        try await sut.run(
            try MoveSliderOperator(
                frame: Element.Frame(x: 0, y: 0, width: 100, height: 40),
                from: 0,
                to: 0.5,
                duration: 0.4
            )
        )
        try await sut.run(RespondBiometricOperator(.match))
        try await sut.run(SetAppearanceOperator(.dark))
        try await sut.run(SetContentSizeOperator(.large))
        try await sut.run(SetContrastOperator(.increased))
        try await sut.run(
            try SetPrivacyOperator(decision: .grant, bundleID: "com.example", services: [.camera])
        )
        try await sut.run(SetLocationOperator(.fixed(try Coordinate(latitude: 0, longitude: 0))))
        try await sut.run(try SetStatusBarOperator(time: "9:41"))
        try await sut.run(SetOrientationOperator(.landscapeLeft))
        try await sut.run(SetHingeOperator(.unfolded))
        _ = try await sut.run(HingeAngleOperator())
        try await sut.run(SetHingeAngleOperator(degrees: 90))
        try await sut.run(SetHardwareKeyboardOperator(.disconnected))
        try await sut.run(try SetKeyboardLanguageOperator("ko"))
        try await sut.run(SetAppAccessibilityOperator(.enabled))
        _ = try await sut.run(AppAccessibilityOperator())
        try await sut.run(try AddMediaOperator(paths: ["/etc/hosts"]))
        try await sut.run(AddCertificateOperator(path: "/etc/hosts", root: true))
        try await sut.run(ResetKeychainOperator())
        try await sut.run(OpenURLOperator(try #require(URL(string: "https://example.com"))))
        try await sut.run(
            try PushNotificationOperator(bundleID: "com.example", payload: #"{"aps":{"alert":"hi"}}"#)
        )
        try await sut.run(SetPasteboardOperator("hi"))
        _ = try await sut.run(ReadPasteboardOperator())
        
        // Then
        #expect(backend.reached == Set(Digit.Operation.allCases))
    }
    
    // MARK: - Public
    // MARK: - Private
}
