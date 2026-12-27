//
//  WindowFilm.swift
//  Digit
//
//  Created by JSilver on 12/26/26.
//

import Foundation

/// The frames macOS gives of one window, all of one size, until it is ended.
protocol WindowFilm: Sendable {
    var size: VideoSize { get }
    
    /// Takes one picture by itself, which macOS gives of a window it gives no frames of too.
    func picture() async throws -> Picture
    
    func begin() async throws
    func read() -> FilmReading
    
    /// Returns within seconds, whether or not macOS says that it has stopped. What came before is
    /// still to be read.
    func end() async
}
