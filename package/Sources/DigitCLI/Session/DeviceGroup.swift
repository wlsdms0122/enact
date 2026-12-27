//
//  DeviceGroup.swift
//  DigitCLI
//
//  Created by JSilver on 8/16/26.
//

import ArgumentParser
import Digit
import Foundation

public struct DeviceGroup: AsyncParsableCommand {
    // MARK: - Property
    public static let configuration = CommandConfiguration(
        commandName: "device",
        abstract: "Do one thing to one device.",
        discussion: """
            These take no lock. Whoever holds a device does the work from its \
            own process, and a command that locked would block that process. \
            So whoever holds one keeps out other holders, not a stray \
            `enact device tap`. A caller that has to keep others out takes the \
            lock itself; lock-path says where it is.
            """,
        subcommands: operations
    )
    
    private static let operations: [any ParsableCommand.Type] = [
        ListTargets.self,
        Lookup.self,
        LockPath.self,
        Capabilities.self,
        ListPermissions.self,
        RequestPermission.self,
        Create.self,
        Clone.self,
        Delete.self,
        Boot.self,
        Shutdown.self,
        Reboot.self,
        Erase.self,
        InstallApp.self,
        UninstallApp.self,
        LaunchApp.self,
        ActivateApp.self,
        TerminateApp.self,
        ReadAppState.self,
        ListApps.self,
        AppContainer.self,
        AppGroups.self,
        PushNotification.self,
        OpenURL.self,
        ListWindows.self,
        ListMenu.self,
        ChooseMenu.self,
        DescribeUI.self,
        DescribeScreen.self,
        Screenshot.self,
        RecordVideo.self,
        RecordLog.self,
        StreamVideo.self,
        RecordInput.self,
        Session.self,
        Tap.self,
        LongPress.self,
        Swipe.self,
        Drag.self,
        TwoFingerDrag.self,
        Gesture.self,
        Touch.self,
        Click.self,
        DragPointer.self,
        Scroll.self,
        TypeText.self,
        InsertText.self,
        PressKey.self,
        Key.self,
        PressButton.self,
        LongPressButton.self,
        HoldButton.self,
        ReleaseInput.self,
        MoveSlider.self,
        PerformAction.self,
        RespondBiometric.self,
        SetAppearance.self,
        SetContentSize.self,
        SetContrast.self,
        SetPrivacy.self,
        SetLocation.self,
        SetStatusBar.self,
        SetOrientation.self,
        SetHinge.self,
        ReadHingeAngle.self,
        SetHingeAngle.self,
        SetHardwareKeyboard.self,
        SetKeyboardLanguage.self,
        ReadAppAccessibility.self,
        SetAppAccessibility.self,
        AddMedia.self,
        AddCertificate.self,
        ResetKeychain.self,
        ReadPasteboard.self,
        SetPasteboard.self
    ]
    
    // MARK: - Initializer
    public init() {}
    
    // MARK: - Public
    // MARK: - Private
}
