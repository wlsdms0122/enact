//
//  EnactVocabulary.swift
//  EnactWarp
//
//  Created by JSilver on 10/31/26.
//

import Digit
import Foundation
import Warp
import WarpStandard
import WarpSyntax
import WarpYAML

/// What Enact lends a scenario: the library document the binary carries,
/// written in the YAML notation over the native verbs, the natives, and the
/// standard vocabulary, with the front end a scenario written over them is
/// read with.
package struct EnactVocabulary: Sendable {
    // MARK: - Property
    // The structs a look returns and a verb takes.
    package static let screenType: Warp.Name = "Enact.Screen"
    static let snapshotType: Warp.Name = "Enact.Snapshot"
    static let frameType: Warp.Name = "Enact.Frame"
    static let pointType: Warp.Name = "Enact.Point"
    static let windowType: Warp.Name = "Enact.Window"
    static let menuItemType: Warp.Name = "Enact.MenuItem"
    
    // The words a verb takes, each set an enum of its own.
    package static let role = WordSet<Role>("Enact.Role")
    package static let direction = WordSet<Direction>("Enact.Direction")
    package static let button = WordSet<Button>("Enact.Button")
    package static let modifier = WordSet<Modifier>("Enact.Modifier")
    static let pointerButton = WordSet<PointerButton>("Enact.PointerButton")
    package static let biometricOutcome = WordSet<BiometricOutcome>("Enact.BiometricOutcome")
    package static let appearance = WordSet<Appearance>("Enact.Appearance")
    package static let contentSize = WordSet<ContentSize>("Enact.ContentSize")
    package static let contrast = WordSet<Contrast>("Enact.Contrast")
    package static let orientation = WordSet<Orientation>("Enact.Orientation")
    package static let privacyDecision = WordSet<SetPrivacyOperator.Decision>("Enact.PrivacyDecision")
    package static let privacyService = WordSet<PrivacyService>("Enact.PrivacyService")
    package static let dataNetwork = WordSet<DataNetwork>("Enact.DataNetwork")
    package static let wifiMode = WordSet<WifiMode>("Enact.WifiMode")
    package static let cellularMode = WordSet<CellularMode>("Enact.CellularMode")
    package static let batteryState = WordSet<BatteryState>("Enact.BatteryState")
    static let appState = WordSet<AppState>("Enact.AppState")
    
    // The modules the front end is handed beside the scenarios, whose names no
    // scenario is the module of.
    package static let modules: Set<String> = ["Enact", "Native", "Standard"]
    
    // The declarations of what the natives module brings, which the front end
    // reads apart from it: its types, part of the module `Enact` a scenario
    // uses, and its natives, the module `Native` only the library uses, since
    // each is named as the verb that calls it.
    private static let typeDeclarations = Dependency.interface(Data(Library.types.utf8), module: "Enact")
    private static let nativeDeclarations = Dependency.interface(Data(Library.natives.utf8), module: "Native")
    
    // Every standard bundle but running at once: a scenario drives one device.
    private static let standard = Module.sharedGround
        + Module.logic
        + Module.math
        + Module.text
        + Module.collection
        + Module.optional
        + Module.control
    
    /// The library as it is written.
    package static let libraryText = Library.text
    
    let library: Value
    
    // What every link holds beside the scenarios.
    package let linkables: [Module]
    
    // MARK: - Initializer
    init(natives: Module) throws {
        let library = try BinaryEncoding().value(
            from: try YAMLFrontend().depending(on: [Self.typeDeclarations, Self.nativeDeclarations]).document(from: Library.text).document
        )
        
        self.library = library
        self.linkables = [try Loader().load(library), natives] + Self.standard
    }
    
    // MARK: - Public
    /// The types a scenario uses, as the module `Enact` declares them.
    package static func declaredTypes() throws -> [Warp.Name: TypeDeclaration] {
        try Loader().interface(try TextEncoding().value(from: Library.types)).types
    }
    
    /// The front end a scenario is read with: depending on the scenarios it may
    /// use, each the module of the name it declares, and on the module `Enact`,
    /// the library and the types beside it. The scenarios come first, so the
    /// text a refusal says it stands in is a position among them.
    package func frontend(dependingOn scenarios: [(module: String, text: String)] = []) throws -> YAMLFrontend {
        try YAMLFrontend().depending(
            on: scenarios.map { scenario in .text(scenario.text, module: try WarpYAML.Name(scenario.module)) }
                + [.text(Library.text, module: "Enact"), Self.typeDeclarations]
        )
    }
    
    // MARK: - Private
}
