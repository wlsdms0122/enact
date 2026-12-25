//
//  Operation.swift
//  Digit
//
//  Created by JSilver on 8/16/26.
//

import Foundation

public enum Operation: String, CaseIterable, Sendable {
    case boot
    case shutdown
    case reboot
    case erase
    case installApp = "install-app"
    case uninstallApp = "uninstall-app"
    case launchApp = "launch-app"
    case activateApp = "activate-app"
    case terminateApp = "terminate-app"
    case appState = "app-state"
    case listApps = "list-apps"
    case appContainer = "app-container"
    case appGroups = "app-groups"
    case openURL = "open-url"
    case pushNotification = "push-notification"
    case listWindows = "list-windows"
    case listMenu = "list-menu"
    case chooseMenu = "choose-menu"
    case describeUI = "describe-ui"
    case describeScreen = "describe-screen"
    case screenshot
    case recordVideo = "record-video"
    case recordLog = "record-log"
    case streamVideo = "stream-video"
    case recordInput = "record-input"
    case tap
    case longPress = "long-press"
    case swipe
    case drag
    case twoFingerDrag = "two-finger-drag"
    case gesture
    case touch
    case click
    case dragPointer = "drag-pointer"
    case scroll
    case typeText = "type-text"
    case insertText = "insert-text"
    case pressKey = "press-key"
    case key
    case releaseInput = "release-input"
    case pressButton = "press-button"
    case longPressButton = "long-press-button"
    case button
    case moveSlider = "move-slider"
    case performAction = "perform-action"
    case respondBiometric = "respond-biometric"
    case setAppearance = "set-appearance"
    case setContentSize = "set-content-size"
    case setContrast = "set-contrast"
    case setPrivacy = "set-privacy"
    case setLocation = "set-location"
    case setStatusBar = "set-status-bar"
    case setOrientation = "set-orientation"
    case setHinge = "set-hinge"
    case hingeAngle = "hinge-angle"
    case setHingeAngle = "set-hinge-angle"
    case setHardwareKeyboard = "set-hardware-keyboard"
    case setKeyboardLanguage = "set-keyboard-language"
    case appAccessibility = "app-accessibility"
    case setAppAccessibility = "set-app-accessibility"
    case addMedia = "add-media"
    case addCertificate = "add-certificate"
    case resetKeychain = "reset-keychain"
    case readPasteboard = "read-pasteboard"
    case setPasteboard = "set-pasteboard"
}
