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
        subcommands: ofEveryDevice,
        groupedSubcommands: [
            CommandGroup(name: "Simulator", subcommands: ofSimulator),
            CommandGroup(name: "Mac", subcommands: ofMac)
        ]
    )
    
    private static let ofEveryDevice: [any ParsableCommand.Type] = [
        ListTargets.self,
        Lookup.self,
        LockPath.self,
        Capabilities.self,
        ListPermissions.self,
        RequestPermission.self,
        LaunchApp.self,
        ActivateApp.self,
        TerminateApp.self,
        ReadAppState.self,
        ListApps.self,
        OpenURL.self,
        DescribeUI.self,
        DescribeScreen.self,
        Screenshot.self,
        RecordVideo.self,
        StreamVideo.self,
        Session.self,
        PressKey.self,
        ReadPasteboard.self,
        SetPasteboard.self
    ]
    
    private static let ofSimulator: [any ParsableCommand.Type] = [
        Create.self,
        Clone.self,
        Delete.self,
        Boot.self,
        Shutdown.self,
        Reboot.self,
        Erase.self,
        InstallApp.self,
        UninstallApp.self,
        AppContainer.self,
        AppGroups.self,
        PushNotification.self,
        RecordLog.self,
        RecordInput.self,
        Tap.self,
        LongPress.self,
        Swipe.self,
        Drag.self,
        TwoFingerDrag.self,
        Gesture.self,
        Touch.self,
        TypeText.self,
        Key.self,
        PressButton.self,
        LongPressButton.self,
        HoldButton.self,
        ReleaseInput.self,
        MoveSlider.self,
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
        ResetKeychain.self
    ]
    
    private static let ofMac: [any ParsableCommand.Type] = [
        ListWindows.self,
        ListMenu.self,
        ChooseMenu.self,
        Click.self,
        DragPointer.self,
        Scroll.self,
        InsertText.self,
        PerformAction.self
    ]
    
    // MARK: - Initializer
    public init() {}
    
    // MARK: - Public
    // MARK: - Private
}
