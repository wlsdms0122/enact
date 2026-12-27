//
//  MacPrivate.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import ApplicationServices
import Foundation

/// The functions of macOS that Digit calls and that are not published, or were withdrawn.
/// None of them is a contract, so each is looked up when it is called, and a macOS without
/// one is told by the name of what is missing.
struct MacPrivate: Sendable {
    private typealias SetWindowLocation = @convention(c) (CGEvent, CGPoint) -> Void
    private typealias PostRecord = @convention(c) (UnsafeRawPointer, UnsafeRawPointer) -> Int32
    private typealias ReadSerialNumber = @convention(c) (pid_t, UnsafeMutableRawPointer) -> Int32
    private typealias SetFrontProcess = @convention(c) (UnsafeRawPointer, UInt32) -> Int32
    private typealias ReadFrontProcess = @convention(c) (UnsafeMutableRawPointer) -> Int32
    private typealias ReadProcess = @convention(c) (UnsafeRawPointer, UnsafeMutablePointer<pid_t>) -> Int32
    private typealias ReadWindowNumber = @convention(c) (AXUIElement, UnsafeMutablePointer<UInt32>) -> Int32
    private typealias ReadConnection = @convention(c) () -> Int32
    private typealias ReadSpaces = @convention(c) (Int32, Int32, CFArray) -> Unmanaged<CFArray>?
    private typealias SetDisclaim = @convention(c) (UnsafeMutablePointer<posix_spawnattr_t?>, Int32) -> Int32
    
    // MARK: - Property
    private static let setWindowLocation = "CGEventSetWindowLocation"
    private static let postRecord = "SLPSPostEventRecordTo"
    private static let readSerialNumber = "GetProcessForPID"
    private static let setFrontProcess = "SetFrontProcessWithOptions"
    private static let readFrontProcess = "_SLPSGetFrontProcess"
    private static let readProcess = "GetProcessPID"
    private static let readWindowNumber = "_AXUIElementGetWindow"
    private static let readConnection = "CGSMainConnectionID"
    private static let readSpaces = "CGSCopySpacesForWindows"
    private static let setDisclaim = "responsibility_spawnattrs_setdisclaim"
    
    private static let skyLight = "/System/Library/PrivateFrameworks/SkyLight.framework/SkyLight"
    
    /// The number of the window an event is of, among the fields of the event.
    private static let windowField = CGEventField(rawValue: 51)
    
    // MARK: - Initializer
    // MARK: - Public
    /// Throws where a function that input to a window goes through is missing.
    func refuseMissing() throws {
        _ = try function(Self.setWindowLocation, as: SetWindowLocation.self)
        _ = try function(Self.postRecord, as: PostRecord.self)
        _ = try function(Self.readSerialNumber, as: ReadSerialNumber.self)
        _ = try function(Self.readFrontProcess, as: ReadFrontProcess.self)
        _ = try function(Self.readProcess, as: ReadProcess.self)
        
        guard Self.windowField != nil else { throw DigitError.functionMissing(name: "the window of an event") }
    }
    
    /// Has an event be of a window, at a point from its top left.
    func aim(_ event: CGEvent, at point: CGPoint, of window: Int) throws {
        let setWindowLocation = try function(Self.setWindowLocation, as: SetWindowLocation.self)
        let fields = [
            Self.windowField,
            .mouseEventWindowUnderMousePointer,
            .mouseEventWindowUnderMousePointerThatCanHandleThisEvent
        ]
        
        for case let field? in fields { event.setIntegerValueField(field, value: Int64(window)) }
        
        setWindowLocation(event, point)
    }
    
    /// Tells one process that a window of its is the key window, or no longer is. The
    /// application in front stays in front and keeps the person's keys.
    func tell(_ process: Int32, thatWindow window: Int, isKey: Bool) throws {
        let postRecord = try function(Self.postRecord, as: PostRecord.self)
        let serialNumber = try serialNumber(of: process, for: "input")
        
        var record = [UInt8](repeating: 0, count: 0xF8)
        
        record[0x04] = 0xF8
        record[0x08] = 0x0D
        record[0x8A] = isKey ? 1 : 2
        withUnsafeBytes(of: UInt32(truncatingIfNeeded: window).littleEndian) { bytes in
            record.replaceSubrange(0x3C..<0x40, with: bytes)
        }
        
        let answer = withUnsafeBytes(of: serialNumber) { serialNumber in
            record.withUnsafeBytes { record in postRecord(serialNumber.baseAddress!, record.baseAddress!) }
        }
        
        guard answer == 0 else {
            throw DigitError.commandFailed(command: "input", message: "macOS did not pass on which window is key (\(answer))")
        }
    }
    
    /// Has one process be the application in front, with all of its windows.
    func bringForward(_ process: Int32) throws {
        let setFrontProcess = try function(Self.setFrontProcess, as: SetFrontProcess.self)
        let serialNumber = try serialNumber(of: process, for: Operation.activateApp.rawValue)
        let answer = withUnsafeBytes(of: serialNumber) { bytes in setFrontProcess(bytes.baseAddress!, 0) }
        
        guard answer == 0 else {
            throw DigitError.commandFailed(
                command: Operation.activateApp.rawValue,
                message: "macOS did not bring process \(process) to the front (\(answer))"
            )
        }
    }
    
    /// The process of the application in front, asked of the window server each time. What
    /// `NSWorkspace` says changes only while a run loop runs, which a command has none of.
    func frontProcess() throws -> Int32 {
        let readFrontProcess = try function(Self.readFrontProcess, as: ReadFrontProcess.self)
        let readProcess = try function(Self.readProcess, as: ReadProcess.self)
        var serialNumber: (UInt32, UInt32) = (0, 0)
        var process: pid_t = 0
        
        let isRead = withUnsafeMutableBytes(of: &serialNumber) { bytes in
            readFrontProcess(bytes.baseAddress!) == 0 && readProcess(bytes.baseAddress!, &process) == 0
        }
        
        guard isRead else {
            throw DigitError.unreadableOutput(of: "the application in front", reason: "macOS did not say which it is")
        }
        
        return process
    }
    
    /// The number of the window an accessibility element is, nil where macOS does not say.
    func windowNumber(of element: AXUIElement) -> Int? {
        guard let readWindowNumber = try? function(Self.readWindowNumber, as: ReadWindowNumber.self) else { return nil }
        
        var number: UInt32 = 0
        
        return readWindowNumber(element, &number) == 0 && number != 0 ? Int(number) : nil
    }
    
    /// The Spaces a window is on, current or not. A window that was closed is on none, and one
    /// that is minimized, hidden or only taken off the screen stays on its own.
    func spaces(of window: Int) throws -> [Int] {
        let readConnection = try function(Self.readConnection, as: ReadConnection.self)
        let readSpaces = try function(Self.readSpaces, as: ReadSpaces.self)
        let everySpace: Int32 = 7
        
        return readSpaces(readConnection(), everySpace, [window] as CFArray)?.takeRetainedValue() as? [Int] ?? []
    }
    
    /// Has the process started with the attributes be responsible for itself.
    func disclaim(_ attributes: inout posix_spawnattr_t?) throws {
        let setDisclaim = try function(Self.setDisclaim, as: SetDisclaim.self)
        
        guard setDisclaim(&attributes, 1) == 0 else {
            throw DigitError.commandFailed(command: "starting as itself", message: "macOS did not take it")
        }
    }
    
    // MARK: - Private
    /// What macOS names the process by in the functions that take no process id.
    private func serialNumber(of process: Int32, for command: String) throws -> (UInt32, UInt32) {
        let readSerialNumber = try function(Self.readSerialNumber, as: ReadSerialNumber.self)
        var serialNumber: (UInt32, UInt32) = (0, 0)
        
        guard withUnsafeMutableBytes(of: &serialNumber, { bytes in readSerialNumber(process, bytes.baseAddress!) }) == 0 else {
            throw DigitError.commandFailed(command: command, message: "macOS has no process \(process)")
        }
        
        return serialNumber
    }
    
    private func function<Function>(_ name: String, as _: Function.Type) throws -> Function {
        // Among everything the process has loaded, which SkyLight is made part of.
        let loaded = UnsafeMutableRawPointer(bitPattern: -2)
        
        guard let symbol = dlsym(loaded, name) ?? dlopen(Self.skyLight, RTLD_LAZY).flatMap({ library in dlsym(library, name) }) else {
            throw DigitError.functionMissing(name: name)
        }
        
        return unsafeBitCast(symbol, to: Function.self)
    }
}
