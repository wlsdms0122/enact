//
//  DigitError.swift
//  Digit
//
//  Created by JSilver on 8/16/26.
//

import Foundation

public enum DigitError: Error, CustomStringConvertible {
    case targetNotFound(udid: String)
    case untypeableCharacter(Character, keyboards: [String])
    case outOfRange(field: String, value: Int, allowed: ClosedRange<Int>)
    case outOfInterval(field: String, value: Double, allowed: ClosedRange<Double>)
    case offScreen(Point, screen: Screen)
    case offWindow(Point, window: Int, size: Screen)
    case nothingToDo(field: String)
    case tooFew(field: String, count: Int, least: Int)
    case malformedPayload(reason: String)
    case commandFailed(command: String, message: String)
    case noSuchOption(field: String, value: String, available: [String])
    case notPositive(field: String, value: Double)
    case deviceBusy(udid: String)
    case videoUnclosed(udid: String, marker: String, left: String)
    case recordingFailed(reason: String)
    case filmedElsewhere
    case interrupted
    case ambiguousAlias(alias: String, candidates: [DeviceInfo])
    case unreadableOutput(of: String, reason: String)
    case noSuchContainer(bundleID: String, container: String)
    case joinedJamo(Character, after: Character)
    case noSoftwareKeyboard
    case outOfPhase(reason: String)
    case noSuchKey(name: String, reason: String)
    case keyboardFailed(reason: String)
    case unwritable(path: String, reason: String)
    case notURL(String)
    case noSuchFile(path: String)
    case windowUnnamed
    case windowOnSimulator(Int)
    case notForMac(command: String)
    case noSuchWindow(Int)
    case windowOutOfReach(Int)
    case windowRefused(Int, reason: String)
    case inputUnfinished(reason: String)
    case permissionMissing([Permission])
    case locked
    case notRunning(bundleID: String)
    case noSuchMenuItem(path: [String], reason: String)
    case actionFailed(String, reason: String)
    case keyMissing(name: String)
    case functionMissing(name: String)
    
    // MARK: - Property
    public var refusesArgument: Bool {
        switch self {
        case .untypeableCharacter, .joinedJamo, .outOfRange, .outOfInterval, .offScreen, .offWindow, .nothingToDo,
            .tooFew, .malformedPayload, .noSuchOption, .notPositive, .outOfPhase, .noSuchKey, .unwritable, .notURL,
            .noSuchFile, .windowUnnamed, .windowOnSimulator, .notForMac:
            return true
        
        case .targetNotFound, .commandFailed, .deviceBusy, .videoUnclosed, .recordingFailed, .filmedElsewhere,
            .interrupted, .ambiguousAlias, .unreadableOutput, .noSuchContainer, .noSoftwareKeyboard,
            .keyboardFailed, .noSuchWindow, .windowOutOfReach, .windowRefused, .inputUnfinished,
            .permissionMissing, .locked, .notRunning, .noSuchMenuItem, .actionFailed, .keyMissing, .functionMissing:
            return false
        }
    }
    
    public var description: String {
        switch self {
        case let .targetNotFound(udid):
            return "no such device: \(udid)"
        
        case let .untypeableCharacter(character, keyboards):
            return keyboards.isEmpty
                ? "'\(character)' is on no key of this device's keyboard"
                : "'\(character)' is on no key of this device's keyboards (\(keyboards.joined(separator: ", ")))"
        
        case let .notPositive(field, value):
            return "\(field) is \(value), which has to be more than zero"
        
        case let .nothingToDo(field):
            return "\(field) is empty, so this would change nothing"
        
        case let .tooFew(field, count, least):
            return "\(field) holds \(count), and needs at least \(least)"
        
        case let .malformedPayload(reason):
            return "payload is \(reason)"
        
        case let .commandFailed(command, message):
            return message.isEmpty ? "\(command) failed" : "\(command): \(message)"
        
        case let .noSuchOption(field, value, available):
            return "no \(field) is named '\(value)'. There are: "
                + available.joined(separator: ", ")
        
        case let .outOfRange(field, value, allowed):
            return "\(field) is \(value), outside \(allowed.lowerBound)…\(allowed.upperBound)"
        
        case let .outOfInterval(field, value, allowed):
            return "\(field) is \(value), outside \(allowed.lowerBound)…\(allowed.upperBound)"
        
        case let .offScreen(point, screen):
            return "the point \(point.x),\(point.y) is off the screen, which is \(screen.width) by \(screen.height)"
        
        case let .offWindow(point, window, size):
            return "the point \(point.x),\(point.y) is off window \(window), which is \(size.width) by \(size.height)"
        
        case let .deviceBusy(udid):
            return "\(udid) is in use"
        
        case let .videoUnclosed(udid, marker, left):
            return "\(udid): a video recording was attempted and its close never confirmed"
                + (left.isEmpty ? "" : " (\(left))")
                + ". It may have failed to start, or it may still be open in a process that "
                + "is gone and only a reboot can close. No other is started while \(marker) is there"
        
        case let .recordingFailed(reason):
            return "the recorder failed: \(reason)"
        
        case .filmedElsewhere:
            return "another process records or streams a window of this Mac, or did and still runs, "
                + "and macOS captures for one at a time"
        
        case .interrupted:
            return "interrupted"
        
        case let .ambiguousAlias(alias, candidates):
            let seen = candidates
                .map { "\($0.name)(\($0.udid.prefix(8)))" }
                .joined(separator: ", ")
            
            return candidates.isEmpty
                ? "no simulator is \(alias)"
                : "\(candidates.count) simulators are \(alias): \(seen)"
        
        case let .keyboardFailed(reason):
            return "the hardware keyboard failed: \(reason)"
        
        case let .unreadableOutput(what, reason):
            return "could not read \(what): \(reason)"
        
        case let .noSuchContainer(bundleID, container):
            return "\(bundleID) has no \(container) container on this device"
        
        case let .joinedJamo(jamo, previous):
            return "'\(previous)\(jamo)' cannot be typed as written: the Korean keyboard composes "
                + "'\(jamo)' into the '\(previous)' before it"
        
        case .noSoftwareKeyboard:
            return "no software keyboard is on the screen to type with. One comes up for a field "
                + "that has the focus, a connected hardware keyboard keeps it away, "
                + "and a device's first software keyboard stays behind its introduction until "
                + "Continue is tapped"
        
        case let .outOfPhase(reason):
            return reason
        
        case let .noSuchKey(name, reason):
            return "no key '\(name)': \(reason)"
        
        case let .unwritable(path, reason):
            return "cannot write \(path): \(reason)"
        
        case let .notURL(text):
            return "'\(text)' is not a URL: it has to begin with a scheme, as https: does"
        
        case let .noSuchFile(path):
            return "no file is at '\(path)'"
        
        case .windowUnnamed:
            return "no window is named: on a Mac this is done to one window, by the number list-windows gives it"
        
        case let .windowOnSimulator(number):
            return "window \(number) is named, and a simulator has no windows: this is done to its screen"
        
        case let .notForMac(command):
            return "\(command) is for a simulator, and this names the Mac"
        
        case let .noSuchWindow(number):
            return "no window is \(number)"
        
        case let .windowOutOfReach(number):
            return "accessibility does not give window \(number): it may be on another Space"
        
        case let .windowRefused(number, reason):
            return "window \(number) takes no input: \(reason)"
        
        case let .inputUnfinished(reason):
            return "only part of the input was sent: \(reason)"
        
        case let .permissionMissing(permissions):
            return "this Mac does not allow this program "
                + permissions.map(\.rawValue).joined(separator: " and ")
                + ". The person at it turns that on in its settings, under Privacy & Security, as "
                + permissions.map(\.titleOnMac).joined(separator: " and ")
        
        case .locked:
            return "the Mac is locked"
        
        case let .notRunning(bundleID):
            return "\(bundleID) is not running"
        
        case let .noSuchMenuItem(path, reason):
            return "\(path.joined(separator: " > ")): \(reason)"
        
        case let .actionFailed(action, reason):
            return "'\(action)' was not done: \(reason)"
        
        case let .keyMissing(name):
            return "a Mac has no key '\(name)'"
        
        case let .functionMissing(name):
            return "this version of macOS does not have \(name), which this is done through"
        }
    }
    
    // MARK: - Initializer
    // MARK: - Public
    // MARK: - Private
}
