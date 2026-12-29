//
//  Device.swift
//  Digit
//
//  Created by JSilver on 8/16/26.
//

import Foundation

public struct Device: @unchecked Sendable {
    // MARK: - Property
    public var info: DeviceInfo { backend.info }
    /// What the device allows this program now. Reading it asks the person for nothing.
    public var permissions: [PermissionState] {
        Permission.allCases.map { permission in
            PermissionState(permission: permission, isGranted: backend.isGranted(permission))
        }
    }
    
    private let backend: DeviceBackend
    private let dispatchTable: DispatchTable
    private let lock: DeviceLock
    
    // MARK: - Initializer
    init(backend: DeviceBackend, lock: DeviceLock = DeviceLock()) {
        self.backend = backend
        self.dispatchTable = backend.dispatchTable
        self.lock = lock
    }
    
    // MARK: - Public
    public func supports(_ operation: Operation) async throws -> Bool {
        guard dispatchTable.operations.contains(operation) else { return false }
        
        return try await backend.supports(operation)
    }
    
    /// Whether it does an operation to the surface. The surface says nothing of an operation
    /// every device does to the same thing.
    public func supports(_ operation: Operation, on surface: Surface) async throws -> Bool {
        guard try await supports(operation) else { return false }
        
        return !dispatchTable.windowed.contains(operation) || backend.info.kind.surface == surface
    }
    
    public func capabilities() async throws -> Set<Operation> {
        var supported: Set<Operation> = []
        
        for operation in dispatchTable.operations where try await supports(operation) { supported.insert(operation) }
        
        return supported
    }
    
    /// The permissions any of the operations needs and this program does not have now. It
    /// asks the person for none.
    public func missingPermissions(for operations: Set<Operation>) -> [Permission] {
        let missing = Set(operations.flatMap(backend.missingPermissions))
        
        return Permission.allCases.filter(missing.contains)
    }
    
    /// Has the person at the device asked for a permission, the first this program does not
    /// have where none is named, without waiting for the answer. It answers which was asked
    /// for, nil where there was nothing to ask.
    public func requestPermission(_ named: Permission? = nil) -> Permission? {
        let wanted = named.map { permission in [permission] } ?? Permission.allCases
        
        guard let missing = wanted.first(where: { permission in !backend.isGranted(permission) }) else { return nil }
        
        backend.request(missing)
        
        return missing
    }
    
    public func run<O: Operator>(_ operation: O) async throws -> O.Result {
        guard let perform = dispatchTable.body(for: O.self) else {
            throw CapabilityError(operation: O.operation, target: backend.info)
        }
        
        try refuseUnfit(operation)
        
        // What the device's frameworks throw leaves Digit as a DigitError, so a
        // caller tells every failure of an operation by Digit's own errors.
        do {
            return try await perform(operation)
        } catch let error as DigitError {
            throw error
        } catch let error as CapabilityError {
            throw error
        } catch is CancellationError {
            throw DigitError.interrupted
        } catch {
            throw DigitError.commandFailed(command: O.operation.rawValue, message: Self.message(of: error))
        }
    }
    
    /// The two operations that are more than a dispatch record while the work
    /// runs, and hand back how the work went beside what came of the recording:
    /// one the recorder could not close is lost, whatever the work did. One
    /// that never started, so the work never ran, is thrown as
    /// `UnstartedRecording`; a run stopped while it was starting is `interrupted`.
    /// A path that cannot be written to is refused before anything starts.
    /// One the device ended is lost too. The work goes on past that, or is cancelled
    /// with it where it is only there to keep the recording.
    /// A simulator records one video at a time, and a Mac any number of its windows at once,
    /// all by one process.
    public func recordVideo<Work: Sendable>(
        of window: Int? = nil,
        to path: String,
        stoppingWhenLost: Bool = false,
        while running: @escaping @Sendable () async throws -> Work
    ) async throws -> Recorded<Work> {
        guard let start = dispatchTable.body(for: RecordVideoOperator.self) else {
            throw CapabilityError(operation: .recordVideo, target: backend.info)
        }
        
        // The lease marks the video open before the recorder starts, so a
        // cancelled task takes none.
        guard !Task.isCancelled else { throw DigitError.interrupted }
        
        let operation = try RecordVideoOperator(window: window, path: path)
        
        try refuseUnfit(operation)
        
        guard window == nil else {
            return try await record(
                starting: { try await start(operation) },
                stoppingWhenLost: stoppingWhenLost,
                while: running
            )
        }
        
        do {
            return try await VideoLease(lock: lock).recording(on: backend.info.udid, to: path) { lease in
                // A video is closed once its recorder stops, whether or not its file was
                // kept, and stays open where it does not.
                try await record(
                    starting: {
                        let recording = try await start(operation)
                        
                        return Recording(
                            loss: { await recording.lost() },
                            end: {
                                do {
                                    try await recording.stop()
                                } catch let unkept as UnkeptRecording {
                                    try lease.closed()
                                    
                                    throw unkept.reason
                                }
                                
                                try lease.closed()
                            }
                        )
                    },
                    stoppingWhenLost: stoppingWhenLost,
                    while: running
                )
            }
        } catch let unstarted as UnstartedRecording {
            throw unstarted
        } catch DigitError.interrupted {
            throw DigitError.interrupted
        } catch {
            throw UnstartedRecording(reason: Self.recorderFailure(error, while: "opening"))
        }
    }
    
    /// Logs stream beside one another and beside a video.
    public func recordLog<Work: Sendable>(
        to path: String,
        matching predicate: String?,
        stoppingWhenLost: Bool = false,
        while running: @escaping @Sendable () async throws -> Work
    ) async throws -> Recorded<Work> {
        guard let start = dispatchTable.body(for: RecordLogOperator.self) else {
            throw CapabilityError(operation: .recordLog, target: backend.info)
        }
        
        let operation = try RecordLogOperator(path: path, predicate: predicate)
        
        return try await record(
            starting: { try await start(operation) },
            stoppingWhenLost: stoppingWhenLost,
            while: running
        )
    }
    
    // MARK: - Private
    /// Refuses an operation that names a window where the device has none or names none where
    /// it has, and one the person has not permitted.
    private func refuseUnfit<O: Operator>(_ operation: O) throws {
        if let windowed = operation as? any WindowedOperator {
            try windowed.refuseUnfit(for: backend.info.kind.surface)
        }
        
        let missing = missingPermissions(for: [O.operation])
        
        guard missing.isEmpty else { throw DigitError.permissionMissing(missing) }
    }
    
    private func record<Work: Sendable>(
        starting start: @escaping @Sendable () async throws -> Recording,
        stoppingWhenLost: Bool,
        while running: @escaping @Sendable () async throws -> Work
    ) async throws -> Recorded<Work> {
        let signals = SignalWaiter()
        defer { signals.disarm() }
        
        let recording: Recording
        
        // A signal sent to the whole process group can end the recorder before
        // it starts, so a start that fails after one is the run stopped.
        do {
            recording = try await signals.cancelling(start)
        } catch {
            if error is CancellationError || signals.hasArrived { throw DigitError.interrupted }
            
            throw UnstartedRecording(reason: Self.recorderFailure(error, while: "starting"))
        }
        let work = Task { try await running() }
        let onSignal = Task {
            await signals.wait()
            work.cancel()
        }
        
        if stoppingWhenLost {
            Task {
                if await recording.lost() != nil { work.cancel() }
            }
        }
        
        let outcome = await withTaskCancellationHandler {
            await work.result
        } onCancel: {
            work.cancel()
        }
        
        onSignal.cancel()
        
        var lost: DigitError?
        
        do {
            let stopping = Task { try await recording.stop() }
            try await stopping.value
        } catch {
            lost = Self.recorderFailure(error, while: "closing")
        }
        
        // The device ending it is why, whatever its closing failed with after that.
        if let ended = await recording.lost() { lost = ended }
        
        return Recorded(outcome: outcome.mapError(Self.carried), lost: lost)
    }
    
    /// What the work failed with, as the caller is told it.
    private static func carried(_ error: any Error) -> any Error {
        error is CancellationError ? DigitError.interrupted : error
    }
    
    /// A framework error's own description where it writes one, and what it is
    /// otherwise.
    private static func message(of error: any Error) -> String {
        if let described = (error as? LocalizedError)?.errorDescription { return described }
        
        let bridged = error as NSError
        
        guard bridged.userInfo[NSLocalizedDescriptionKey] != nil else { return String(describing: error) }
        
        return bridged.localizedDescription
    }
    
    private static func recorderFailure(_ error: any Error, while doing: String) -> DigitError {
        if let digit = error as? DigitError { return digit }
        
        return .recordingFailed(reason: "\(doing) the recording: \(error)")
    }
}
