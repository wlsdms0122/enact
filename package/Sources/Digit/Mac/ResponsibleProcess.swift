//
//  ResponsibleProcess.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

/// Has macOS look at the permissions of this program and not at those of the one that
/// started it. macOS looks at the process it holds responsible, which for a command
/// started in a terminal is the terminal.
public struct ResponsibleProcess {
    /// Puts a program in the place of this process, which is then responsible for itself. It
    /// returns only by throwing.
    typealias Replace = @MainActor (_ program: String, _ arguments: [String], _ environment: [String: String]) throws -> Void
    
    // MARK: - Property
    /// Holds the process that has been replaced already, which keeps its number through it.
    /// Another process that inherits it has another number.
    static let marker = "DIGIT_RESPONSIBLE_PROCESS"
    
    private let process: Int32
    private let environment: [String: String]
    private let replace: Replace
    
    // MARK: - Initializer
    public init() {
        self.init(
            process: getpid(),
            environment: ProcessInfo.processInfo.environment,
            replace: Self.replaceProcess
        )
    }
    
    init(process: Int32, environment: [String: String], replace: @escaping Replace) {
        self.process = process
        self.environment = environment
        self.replace = replace
    }
    
    // MARK: - Public
    /// Starts the program again in this process, or does nothing where it has been. What
    /// standard input still holds, the signals and the exit status stay this process's.
    /// Nothing may have been read from standard input before it.
    ///
    /// The program starts with the signals blocked that the calling thread blocks. The main
    /// thread's are the ones this process was started with, and a thread that runs tasks
    /// blocks more.
    @MainActor
    public func become(
        program: String? = Bundle.main.executablePath,
        arguments: [String] = CommandLine.arguments
    ) throws {
        guard environment[Self.marker] != "\(process)" else { return }
        
        guard let program else {
            throw DigitError.commandFailed(command: "starting as itself", message: "macOS does not say where the program is")
        }
        
        try replace(program, arguments, environment.merging([Self.marker: "\(process)"]) { _, own in own })
    }
    
    // MARK: - Private
    @MainActor
    private static func replaceProcess(
        _ program: String,
        _ arguments: [String],
        _ environment: [String: String]
    ) throws {
        var attributes: posix_spawnattr_t?
        
        posix_spawnattr_init(&attributes)
        defer { posix_spawnattr_destroy(&attributes) }
        
        posix_spawnattr_setflags(&attributes, Int16(POSIX_SPAWN_SETEXEC))
        try MacPrivate().disclaim(&attributes)
        
        var words = arguments.map { word in strdup(word) } + [nil]
        var variables = environment.map { name, value in strdup("\(name)=\(value)") } + [nil]
        defer { (words + variables).forEach { text in free(text) } }
        
        let failure = posix_spawn(nil, program, nil, &attributes, &words, &variables)
        
        throw DigitError.commandFailed(command: "starting as itself", message: String(cString: strerror(failure)))
    }
}
