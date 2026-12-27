//
//  MacBackendTests.swift
//  DigitTests
//
//  Created by JSilver on 12/25/26.
//

@testable import Digit
import Foundation
import Testing

@Suite("A Mac does the operations its specification gives it, by the permissions they need")
struct MacBackendTests {
    // MARK: - Property
    private static let supported: Set<Digit.Operation> = [
        .listWindows, .describeUI, .describeScreen, .screenshot, .listMenu, .chooseMenu, .click, .dragPointer, .scroll,
        .pressKey, .insertText, .performAction, .launchApp, .activateApp, .terminateApp, .appState, .listApps, .openURL,
        .setPasteboard, .readPasteboard, .recordVideo, .streamVideo
    ]
    
    // MARK: - Initializer
    // MARK: - Test
    @Test("it supports these and no other, permitted or not", arguments: [Set(Permission.allCases), []])
    func supportsWhatAMacDoes(_ permitted: Set<Permission>) async throws {
        // Given
        let stage = MacStage()
        stage.permitted = permitted
        let sut = stage.device()
        
        // When / Then
        #expect(try await sut.capabilities() == Self.supported)
    }
    
    @Test("an operation without its permission is refused by the name of each, and nothing is sent", arguments: [
        ([], ["control", "capture"]),
        ([.control], ["capture"]),
        ([.capture], ["control"])
    ] as [(Set<Permission>, [String])])
    func namesWhatIsMissing(_ permitted: Set<Permission>, _ missing: [String]) async throws {
        // Given
        let stage = MacStage()
        stage.add(window: 7, of: 1)
        stage.permitted = permitted
        let sut = stage.device()
        
        // When
        let refusal = await #expect(throws: DigitError.self) { _ = try await sut.run(ScreenshotOperator(window: 7)) }
        
        // Then
        let error = try #require(refusal)
        
        #expect(!error.refusesArgument)
        for name in ["control", "capture"] {
            #expect(error.description.contains(name) == missing.contains(name))
        }
    }
    
    @Test("what a set of operations lacks is told without doing any")
    func tellsWhatIsMissing() {
        // Given
        let stage = MacStage()
        stage.permitted = []
        let sut = stage.device()
        
        // When / Then
        #expect(sut.missingPermissions(for: [.launchApp, .readPasteboard]) == [])
        #expect(sut.missingPermissions(for: [.launchApp, .click]) == [.control])
        #expect(sut.missingPermissions(for: [.screenshot, .click]) == [.control, .capture])
    }
    
    @Test("each permission is told as it is now")
    func tellsWhatIsGranted() {
        // Given
        let stage = MacStage()
        stage.permitted = [.control]
        let sut = stage.device()
        
        // When / Then
        #expect(sut.permissions == [
            PermissionState(permission: .control, isGranted: true),
            PermissionState(permission: .capture, isGranted: false)
        ])
    }
    
    @Test("the person is asked for one permission, the one named or the first that is missing", arguments: [
        ([], nil, .control),
        ([.control], nil, .capture),
        ([.control, .capture], nil, nil),
        ([], .capture, .capture),
        ([.control], .control, nil)
    ] as [(Set<Permission>, Permission?, Permission?)])
    func asksForOne(_ permitted: Set<Permission>, _ named: Permission?, _ expected: Permission?) {
        // Given
        let stage = MacStage()
        stage.permitted = permitted
        let sut = stage.device()
        
        // When
        let asked = sut.requestPermission(named)
        
        // Then
        #expect(asked == expected)
        #expect(stage.requested == [expected].compactMap { permission in permission })
    }
    
    @Test("telling what is missing, and refusing for it, asks the person for nothing")
    func asksOnlyWhenTold() async {
        // Given
        let stage = MacStage()
        stage.add(window: 7, of: 1)
        stage.permitted = []
        let sut = stage.device()
        
        // When
        _ = sut.permissions
        _ = sut.missingPermissions(for: [.screenshot])
        await #expect(throws: DigitError.self) { _ = try await sut.run(ScreenshotOperator(window: 7)) }
        
        // Then
        #expect(stage.requested == [])
    }
    
    @Test("a simulator allows everything, so there is nothing to ask for")
    func allowsEverythingOnASimulator() {
        // Given
        let sut = Device(backend: TableBackend(kind: .simulator, implementations: []))
        
        // When
        let asked = [sut.requestPermission()] + Permission.allCases.map { permission in sut.requestPermission(permission) }
        
        // Then
        #expect(sut.permissions.map(\.permission) == Permission.allCases)
        #expect(sut.permissions.allSatisfy { state in state.isGranted })
        #expect(asked.allSatisfy { permission in permission == nil })
    }
    
    @Test("an operation of the screen without a window is the caller's to correct")
    func needsAWindow() async throws {
        // Given
        let stage = MacStage()
        stage.permitted = []
        let sut = stage.device()
        
        // When
        let refusals = [
            await #expect(throws: DigitError.self) { _ = try await sut.run(DescribeUIOperator()) },
            await #expect(throws: DigitError.self) { _ = try await sut.run(DescribeScreenOperator()) },
            await #expect(throws: DigitError.self) { _ = try await sut.run(ScreenshotOperator()) },
            await #expect(throws: DigitError.self) { try await sut.run(PressKeyOperator(named: "a")) }
        ]
        
        // Then
        #expect(refusals.allSatisfy { refusal in refusal?.refusesArgument == true })
    }
    
    @Test("what is done to a screen or to a window is done to the one the device has, and the rest to neither", arguments: [
        (DeviceKind.simulator, Surface.screen, true),
        (.simulator, .window, false),
        (.mac, .screen, false),
        (.mac, .window, true)
    ])
    func supportsOneSurface(_ kind: DeviceKind, _ surface: Surface, _ expected: Bool) async throws {
        // Given
        let sut = Device(backend: TableBackend(kind: kind, implementations: [
            .perform { (_: DescribeUIOperator) in [] },
            .perform { (_: PressKeyOperator) in },
            .perform { (_: OpenURLOperator) in }
        ]))
        
        // When / Then
        #expect(try await sut.supports(.describeUI, on: surface) == expected)
        #expect(try await sut.supports(.pressKey, on: surface) == expected)
        #expect(try await sut.supports(.openURL, on: surface))
        #expect(try await !sut.supports(.screenshot, on: surface))
    }
    
    @Test("work on a Mac ends without letting go of anything, having nothing down")
    func releasesNothing() async throws {
        // Given
        let sut = MacStage().device()
        
        // When / Then
        #expect(try await sut.releasingInput { 7 } == 7)
    }
    
    // MARK: - Public
    // MARK: - Private
}
