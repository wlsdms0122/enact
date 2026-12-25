//
//  WindowEvent.swift
//  Digit
//
//  Created by JSilver on 12/25/26.
//

import Foundation

// One thing an application is told, at a point from the top left of the window.
enum WindowEvent: Sendable, Equatable {
    enum ButtonPhase {
        case down
        case dragged
        case up
    }
    
    // What an event puts down or lets go of. The buttons and the wheel are of one pointer.
    enum Control: Hashable {
        case keyWindow
        case pointer
        case modifier(Modifier)
        case key(UInt16)
        case text
        
        // MARK: - Property
        var name: String {
            switch self {
            case .keyWindow: "the key window"
            case .pointer: "the pointer"
            case let .modifier(modifier): modifier.rawValue
            case .key: "the key"
            case .text: "text that is being entered"
            }
        }
        
        // MARK: - Initializer
        // MARK: - Public
        // MARK: - Private
    }
    
    case keyWindow(Bool)
    case button(PointerButton, ButtonPhase, at: Point, count: Int, modifiers: Set<Modifier>)
    case wheel(dx: Int, dy: Int, at: Point)
    // `held` is every modifier that is down once it is sent.
    case modifier(Modifier, isDown: Bool, held: Set<Modifier>)
    case key(UInt16, isDown: Bool, modifiers: Set<Modifier>)
    case text(String, isDown: Bool)
    
    // MARK: - Property
    var control: Control {
        switch self {
        case .keyWindow: .keyWindow
        case .button, .wheel: .pointer
        case let .modifier(modifier, _, _): .modifier(modifier)
        case let .key(code, _, _): .key(code)
        case .text: .text
        }
    }
    
    // Whether it only lets go of what one before it put down.
    var isRelease: Bool {
        switch self {
        case .keyWindow(false), .button(_, .up, _, _, _), .modifier(_, false, _), .key(_, false, _), .text(_, false):
            true
        
        case .keyWindow, .button, .wheel, .modifier, .key, .text:
            false
        }
    }
    
    // What lets go of what this leaves down, nil for one that leaves nothing.
    var release: WindowEvent? {
        switch self {
        case .keyWindow(true):
            .keyWindow(false)
        
        case let .button(button, phase, point, count, modifiers) where phase != .up:
            .button(button, .up, at: point, count: count, modifiers: modifiers)
        
        case let .modifier(modifier, true, held):
            .modifier(modifier, isDown: false, held: held.subtracting([modifier]))
        
        case let .key(code, true, modifiers):
            .key(code, isDown: false, modifiers: modifiers)
        
        case let .text(text, true):
            .text(text, isDown: false)
        
        case .keyWindow, .button, .wheel, .modifier, .key, .text:
            nil
        }
    }
    
    // MARK: - Initializer
    // MARK: - Public
    // MARK: - Private
}
