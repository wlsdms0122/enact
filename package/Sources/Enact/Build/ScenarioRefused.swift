//
//  ScenarioRefused.swift
//  Enact
//
//  Created by JSilver on 11/5/26.
//

import EnactWarp
import Foundation
import Warp
import WarpYAML

/// Scenario texts refused by the front end or by the build, each refusal at
/// the file and the line and column of its text, the way a compiler names
/// them. A refusal the build makes of the vocabulary stands in no file and
/// reads as the build wrote it.
public struct ScenarioRefused: Error, Equatable, CustomStringConvertible {
    public struct Refusal: Sendable, Equatable, CustomStringConvertible {
        // MARK: - Property
        public let file: String?
        public let position: Origin.Position?
        public let message: String
        
        public var description: String {
            switch (file, position) {
            case let (file?, position?):
                "\(file):\(position): \(message)"
            
            case let (file?, nil):
                "\(file): \(message)"
            
            case (nil, _):
                message
            }
        }
        
        // MARK: - Initializer
        /// What the front end refused, with what the search adds to it.
        init(file: String?, refused: AuthoringError, hints: [String]) {
            self.file = file
            self.position = refused.position
            self.message = ([refused.message] + hints).joined(separator: ". ")
        }
        
        /// A file refused as a whole, at no spot of a text.
        init(file: String, because reason: String) {
            self.file = file
            self.position = nil
            self.message = reason
        }
        
        /// A refusal of the document a text was spent into, at the spot of the
        /// text its place reads back to, and the private procedures it names
        /// spelled as the text wrote them. Where the place reads back to no
        /// spot, the message keeps the place the build wrote.
        init(file: String?, refused: any WarpError, origin: Origin?) {
            let position = refused.place.flatMap { place in origin?.position(of: place) }
            let message = position == nil ? refused.description : refused.message
            
            self.file = file
            self.position = position
            self.message = origin?.demangled(message) ?? message
        }
        
        // MARK: - Public
        // MARK: - Private
    }
    
    // MARK: - Property
    public let refusals: [Refusal]
    
    public var description: String {
        refusals.map(\.description).joined(separator: "\n")
    }
    
    // MARK: - Initializer
    init(file: String, because reason: String) {
        self.refusals = [Refusal(file: file, because: reason)]
    }
    
    /// Each refusal of the front end in the text it stands in, by its position
    /// among those handed together. A text handed alone has none. The names are
    /// those the search finds a scenario under, and the unread why each file
    /// whose name it does not know does not read.
    init(
        _ refused: TextRefused,
        in sources: [ScenarioSource],
        finding names: Set<String> = [],
        unread: [ScenarioRefused] = []
    ) {
        self.refusals = refused.refusals.map { refusal in
            let position = refusal.text ?? (sources.count == 1 ? 0 : sources.endIndex)
            let source = sources.indices.contains(position) ? sources[position] : nil
            
            return Refusal(
                file: source?.file,
                refused: refusal,
                hints: source.map { source in Self.hints(on: refusal, in: source, finding: names, unread: unread) } ?? []
            )
        }
    }
    
    /// Every refusal of one scenario's document.
    init(file: String, refused: any WarpError, origin: Origin) {
        self.refusals = Self.each(of: refused).map { refusal in
            Refusal(file: file, refused: refusal, origin: origin)
        }
    }
    
    /// Each refusal of a build at the file of the document its place is in.
    init(_ refused: any WarpError, among documents: [ScenarioDocument]) {
        self.refusals = Self.each(of: refused).map { refusal in
            let found = refusal.place.flatMap { place in
                documents.first { document in
                    Place.Document.of(document.module).identity == place.document.identity
                }
            }
            
            return Refusal(file: found?.file, refused: refusal, origin: found?.origin)
        }
    }
    
    // MARK: - Public
    // MARK: - Private
    /// What the search knows of the names a text writes where the front end
    /// refuses it: a scenario it finds that the text does not write under
    /// `uses:`, and, where the text uses one it does not find, the texts that
    /// do not read, as one of them may declare it.
    private static func hints(
        on refusal: AuthoringError,
        in source: ScenarioSource,
        finding names: Set<String>,
        unread: [ScenarioRefused]
    ) -> [String] {
        guard let position = refusal.position, let text = try? source.text.get(), let header = source.header else { return [] }
        
        let mention = ModuleMention(in: text, at: position)
        let missingUses = Set(mention.modules)
            .intersection(names)
            .subtracting(header.uses + [header.module].compactMap { module in module })
        let lost = Set(mention.written)
            .intersection(header.uses)
            .subtracting(names.union(EnactVocabulary.modules))
        
        return missingUses.sorted().map { module in "The search finds a scenario named \(module): write \(module) under uses" }
            + (lost.isEmpty || unread.isEmpty
                ? []
                : [(["These texts do not read, and one may declare it:"] + unread.map(\.description)).joined(separator: "\n")])
    }
    
    /// A build refuses with every refusal it reached, each at its own place.
    private static func each(of refused: any WarpError) -> [any WarpError] {
        (refused as? BuildRefused)?.refusals ?? [refused]
    }
}
