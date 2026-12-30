//
//  InputRecorder.swift
//  Digit
//
//  Created by JSilver on 11/13/26.
//

import FBControlCore
import FBSimulatorControl
import Foundation

/// Records the input a simulator is given through the test daemon inside it, the way
/// Xcode's UI test recorder does: a recording session of Xcode's XCTDaemonControl,
/// loaded from the Xcode Digit runs with when a recording starts. None of it is a
/// contract, so an Xcode that renames a class or a selector is answered here.
enum InputRecorder {
    /// An Objective-C object handed between the daemon's queue and the caller, which only
    /// the caller uses from then on.
    private struct Unchecked<Value>: @unchecked Sendable {
        // MARK: - Property
        let value: Value
        
        // MARK: - Initializer
        // MARK: - Public
        // MARK: - Private
    }
    
    // MARK: - Property
    private static let frameworks = ["DTXConnectionServices", "XCTestCore", "XCTAutomationSupport", "XCTDaemonControl"]
    /// The variable the device's launchd holds the daemon's socket path in.
    private static let socketVariable = "TESTMANAGERD_SIM_SOCK"
    // What a snapshot reads of each element. An attribute whose value is a list, as
    // the children, is refused by the snapshot's decoder and takes the event with it;
    // children come in the snapshot's own structure.
    private static let attributes = [
        "ElementType", "ElementBaseType", "Parent", "Identifier", "AutomationType", "Traits",
        "Label", "Value", "Frame", "PlaceholderValue"
    ].map { name in "XC_kAXXCAttribute\(name)" }
    
    private static let loading = Result { try load() }
    
    // MARK: - Public
    /// Records the application of the process and, as the daemon follows the screen,
    /// whichever comes to the front after it.
    static func start(
        on simulator: Simulator,
        process: Int32,
        sink: @escaping @Sendable (InputEvent) -> Void
    ) async throws -> InputRecording {
        try loading.get()
        
        let application = try bundleID(of: process)
        let configuration = try configuration()
        let queue = DispatchQueue(label: "digit.input-recording")
        nonisolated(unsafe) let provider = try connectionProvider(for: simulator)
        let closeConnection: @Sendable () -> Void = { _ = provider.perform(NSSelectorFromString("invalidate")) }
        let session: RecordingSession
        
        do {
            session = try await recordingSession(through: provider)
        } catch {
            closeConnection()
            
            throw error
        }
        
        let loss = RecordingLoss()
        let delegate = InputRecordingDelegate(started: application, sink: sink) {
            loss.lose(.recordingFailed(reason: "the device's test daemon ended the recording"))
        }
        nonisolated(unsafe) let held = (session, delegate)
        let close: @Sendable () -> Void = {
            held.0.invalidate()
            closeConnection()
        }
        
        // The session takes the daemon's calls only once it is the channel's exported
        // object, which the session leaves to whoever holds it.
        _ = session.daemonProxy.perform(NSSelectorFromString("setExportedObject:queue:"), with: session, with: queue)
        session.setDelegate(delegate, callbackQueue: queue, logDelegate: nil)
        
        let started = await withCheckedContinuation { continuation in
            session.startRecording(process: process, configuration: configuration) { started in
                continuation.resume(returning: started)
            }
        }
        
        guard started else {
            close()
            
            throw DigitError.recordingFailed(reason: "the test daemon did not start recording process \(process)")
        }
        
        return InputRecording {
            await loss.reason()
        } end: {
            held.0.stopRecording()
            
            // An event the daemon had already sent may still be on the queue, and
            // closing the connection is no loss of a recording already ended.
            await withCheckedContinuation { continuation in
                queue.async {
                    held.1.end()
                    continuation.resume()
                }
            }
            
            close()
            loss.end()
        }
    }
    
    // MARK: - Private
    private static func load() throws {
        let shared = URL(fileURLWithPath: XcodeConfiguration.developerDirectory)
            .deletingLastPathComponent()
            .appending(path: "SharedFrameworks")
        
        for name in frameworks {
            let path = shared.appending(path: "\(name).framework/\(name)").path
            
            guard dlopen(path, RTLD_NOW | RTLD_GLOBAL) != nil else {
                throw DigitError.recordingFailed(reason: "loading \(path): \(String(cString: dlerror()))")
            }
        }
    }
    
    /// A process of a simulator is one of the Mac's, and an executable of iOS stands right
    /// in its bundle.
    private static func bundleID(of process: Int32) throws -> String {
        var path = [UInt8](repeating: 0, count: 4 * Int(MAXPATHLEN))
        let length = Int(proc_pidpath(process, &path, UInt32(path.count)))
        let executable = URL(filePath: String(decoding: path.prefix(max(length, 0)), as: UTF8.self))
        
        guard length > 0,
            let bundle = Bundle(url: executable.deletingLastPathComponent()),
            let bundleID = bundle.bundleIdentifier
        else {
            throw DigitError.recordingFailed(reason: "process \(process), which is in front, is of no application")
        }
        
        return bundleID
    }
    
    private static func connectionProvider(for simulator: Simulator) throws -> NSObject {
        let allocated = try type(named: "XCTSimulatorDeviceDTXConnectionProvider").perform(NSSelectorFromString("alloc"))
        
        // `alloc` hands over the instance and the initializer takes it, returning the
        // one it made, which is the caller's to own.
        guard let made = allocated?.takeUnretainedValue()
            .perform(NSSelectorFromString("initWithSimDevice:serviceName:"), with: simulator.device, with: socketVariable)?
            .takeRetainedValue() as? NSObject
        else {
            throw DigitError.recordingFailed(reason: "the test daemon's connection could not be made")
        }
        
        return made
    }
    
    private static func recordingSession(through provider: NSObject) async throws -> RecordingSession {
        let requesting = try type(named: "XCTDaemonRecordingSession")
        
        let session: Unchecked<RecordingSession> = try await withCheckedThrowingContinuation { continuation in
            let completion: @convention(block) (AnyObject?, NSError?) -> Void = { session, error in
                guard let session else {
                    let reason = error.map { error in error.localizedDescription } ?? "no session came back"
                    
                    continuation.resume(throwing: DigitError.recordingFailed(reason: "the test daemon: \(reason)"))
                    
                    return
                }
                
                continuation.resume(returning: Unchecked(value: unsafeBitCast(session, to: RecordingSession.self)))
            }
            
            _ = requesting.perform(
                NSSelectorFromString("requestSessionWithDTXConnectionProvider:completion:"),
                with: provider,
                with: unsafeBitCast(completion, to: AnyObject.self)
            )
        }
        
        return session.value
    }
    
    private static func configuration() throws -> NSObject {
        let configuration = try type(named: "XCTDaemonRecordingConfiguration").init()
        
        configuration.setValue(attributes, forKey: "applicationSnapshotAttributes")
        configuration.setValue([String: Any](), forKey: "applicationSnapshotParameters")
        configuration.setValue(attributes, forKey: "elementSnapshotAttributes")
        configuration.setValue([String: Any](), forKey: "elementSnapshotParameters")
        
        return configuration
    }
    
    private static func type(named name: String) throws -> NSObject.Type {
        guard let found = NSClassFromString(name) as? NSObject.Type else {
            throw DigitError.recordingFailed(reason: "this Xcode has no \(name)")
        }
        
        return found
    }
}
