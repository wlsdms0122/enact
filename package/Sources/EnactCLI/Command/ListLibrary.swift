//
//  ListLibrary.swift
//  EnactCLI
//
//  Created by JSilver on 12/28/26.
//

import ArgumentParser
import DigitCLI
import Enact
import Foundation

struct ListLibrary: AsyncParsableCommand {
    // MARK: - Property
    static let configuration = CommandConfiguration(
        commandName: "library",
        abstract: "Print what a scenario can be written with: the verbs, what each takes, and the types.",
        discussion: """
            The declarations of the module Enact as they stand in this \
            binary. A parameter with a default, or whose type ends in ?, may \
            be left out. Given a name, prints that one alone, with its \
            description, the hint of each parameter and what it fails with.
            """
    )
    
    @Argument(help: "A procedure, as tap, or a type, as Enact.Point.")
    var name: String?
    
    @OptionGroup var output: OutputOption
    
    // MARK: - Initializer
    // MARK: - Public
    func run() async throws {
        let library = try LibraryListing()
        let listed = try name.map { name in
            guard let only = library.only(name) else { throw ValidationError("the library declares no '\(name)'") }
            
            return only
        }
        
        try output.emit(listed ?? library) {
            let text = LibraryText()
            
            return listed.map(text.whole) ?? text.lines(of: library)
        }
    }
    
    // MARK: - Private
}
