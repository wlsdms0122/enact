//
//  Gate.swift
//  DigitTests
//
//  Created by JSilver on 12/24/26.
//

import Foundation

/// Holds the first that come to it until it is opened, so a test acts while they wait.
/// Whoever comes after them passes.
actor Gate {
    // MARK: - Property
    private let holding: Int
    
    private var isOpen = false
    private var arrivals = 0
    private var waiting: [CheckedContinuation<Void, Never>] = []
    
    // MARK: - Initializer
    init(holding: Int = 1) {
        self.holding = holding
    }
    
    // MARK: - Public
    func pass() async {
        arrivals += 1
        
        guard !isOpen, arrivals <= holding else { return }
        
        await withCheckedContinuation { continuation in waiting.append(continuation) }
    }
    
    func open() {
        isOpen = true
        
        waiting.forEach { continuation in continuation.resume() }
        waiting = []
    }
    
    /// Comes back once all it holds are there.
    func waitForArrival() async {
        while arrivals < holding { await Task.yield() }
    }
    
    // MARK: - Private
}
