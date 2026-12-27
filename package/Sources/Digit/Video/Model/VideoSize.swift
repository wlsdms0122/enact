//
//  VideoSize.swift
//  Digit
//
//  Created by JSilver on 12/26/26.
//

import Foundation

/// The size of a video in pixels, both sides even.
struct VideoSize: Sendable, Equatable {
    // MARK: - Property
    let width: Int
    let height: Int
    
    // MARK: - Initializer
    /// A side of an odd number of pixels is one less, and none is less than 2.
    init(width: Int, height: Int) {
        self.width = max(2, width & ~1)
        self.height = max(2, height & ~1)
    }
    
    // MARK: - Public
    /// This size where it fits, else the largest of its shape that does, or nil where none does.
    func largest(where fits: (VideoSize) -> Bool) -> VideoSize? {
        guard !fits(self) else { return self }
        
        // In steps of two pixels of the longer side.
        var fitting = 0
        var over = max(width, height) / 2
        
        while over - fitting > 1 {
            let middle = (fitting + over) / 2
            
            if fits(scaled(toLonger: middle * 2)) { fitting = middle } else { over = middle }
        }
        
        return fitting > 0 ? scaled(toLonger: fitting * 2) : nil
    }
    
    // MARK: - Private
    private func scaled(toLonger side: Int) -> VideoSize {
        let longer = max(width, height)
        
        return VideoSize(width: width * side / longer, height: height * side / longer)
    }
}
