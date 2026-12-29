//
//  WindowCommandTests.swift
//  DigitCLITests
//
//  Created by JSilver on 12/25/26.
//

import ArgumentParser
import Digit
@testable import DigitCLI
import Foundation
import Testing

@Suite("The commands on a window read what the specification writes")
struct WindowCommandTests {
    // MARK: - Property
    private static let device = ["--udid", "mac", "--window", "7"]
    
    // MARK: - Initializer
    // MARK: - Test
    @Test("what is left out of a click is one press of the left button")
    func readsAClick() throws {
        // Given
        // When
        let bare = try Click.parse(Self.device + ["--point", "-1,2"])
        let full = try Click.parse(
            Self.device + ["--point", "1,2", "--button", "middle", "--count", "3", "--modifier", "shift", "--modifier", "command"]
        )
        
        // Then
        #expect(bare.window == 7 && bare.point == Point(x: -1, y: 2) && bare.button == .left && bare.count == 1)
        #expect(full.button == .middle && full.count == 3 && full.modifiers == [.shift, .command])
    }
    
    @Test("a drag of the pointer takes the steps of a gesture, and its button is the left one where it is left out")
    func readsADrag() throws {
        // Given
        // When
        let line = try DragPointer.parse(Self.device + ["--from", "1,2", "--step", "3,4,0.5"])
        let path = try DragPointer.parse(
            Self.device + ["--from", "1,2", "--step", "0.2", "--step", "-3,4,0.5", "--button", "middle", "--modifier", "shift"]
        )
        
        // Then
        #expect(line.path.from == Point(x: 1, y: 2) && line.path.step == [.move(to: Point(x: 3, y: 4), duration: 0.5)])
        #expect(line.button == .left && line.modifiers.isEmpty)
        #expect(path.path.step == [.rest(duration: 0.2), .move(to: Point(x: -3, y: 4), duration: 0.5)])
        #expect(path.button == .middle && path.modifiers == [.shift])
        #expect(throws: (any Error).self) { try DragPointer.parse(Self.device + ["--from", "1,2"]) }
        #expect(throws: (any Error).self) { try DragPointer.parse(Self.device + ["--from", "1,2", "--to", "3,4"]) }
    }
    
    @Test("a scroll takes whole points, below 0 too", arguments: [
        ("-5,10", true), ("0,-10", true), ("1.5,0", false), ("5", false), ("5,", false)
    ])
    func readsAScroll(_ by: String, _ isRead: Bool) {
        // Given
        // When
        let sut = try? Scroll.parse(Self.device + ["--point", "1,2", "--by", by])
        
        // Then
        #expect((sut != nil) == isRead)
        if let sut { #expect("\(sut.by.dx),\(sut.by.dy)" == by && sut.modifiers.isEmpty) }
    }
    
    @Test("a scroll takes its modifiers as a click does")
    func readsTheModifiersOfAScroll() throws {
        // Given
        // When
        let sut = try Scroll.parse(Self.device + ["--point", "1,2", "--by", "0,5", "--modifier", "command", "--modifier", "shift"])
        
        // Then
        #expect(sut.modifiers == [.command, .shift])
    }
    
    @Test("a video is of a window where one is named, and of the screen where none is")
    func readsAVideo() throws {
        // Given
        // When
        let record = try RecordVideo.parse(Self.device + ["--output", "a.mp4"])
        let stream = try StreamVideo.parse(Self.device + ["--output", "a.mp4", "--format", "fmp4", "--fps", "10"])
        let screen = try RecordVideo.parse(["--udid", "booted", "--output", "a.mp4"])
        
        // Then
        #expect(record.window == 7 && record.output == "a.mp4")
        #expect(stream.window == 7 && stream.format == .fmp4 && stream.fps == 10)
        #expect(screen.window == nil)
        #expect(try PerformAction.parse(["--udid", "booted", "--point", "1,2", "Archive"]).window == nil)
        #expect(try PerformAction.parse(Self.device + ["--point", "1,2", "press"]).window == 7)
    }
    
    @Test("the titles of a menu are its words in order, and a window is no option of a screen's own commands")
    func readsTheRest() throws {
        // Given
        // When
        let menu = try ChooseMenu.parse(["--udid", "mac", "--bundle-id", "com.one", "File", "Export", "PDF…"])
        let screen = try DescribeScreen.parse(["--udid", "booted"])
        
        // Then
        #expect(menu.titles == ["File", "Export", "PDF…"])
        #expect(screen.window == nil)
        #expect(try PressKey.parse(Self.device + ["--key", "a"]).window == 7)
        #expect(throws: (any Error).self) { try InsertText.parse(["--udid", "mac", "text"]) }
    }
    
    @Test("a session carries each of them", arguments: [
        "list-windows", "describe-ui --window 7", "click --window 7 --point 1,2", "scroll --window 7 --point 1,2 --by 0,-5",
        "drag-pointer --window 7 --from 1,2 --step 3,4,0.5 --step 0.2", "insert-text --window 7 'a b'", "list-menu --bundle-id com.one",
        "choose-menu --bundle-id com.one File New", "perform-action --window 7 --point 1,2 press"
    ])
    func aSessionCarriesThem(_ line: String) throws {
        // Given
        // When / Then
        #expect(try SessionInterpreter(udid: "mac").command(Data(line.utf8)) != nil)
    }
    
    // MARK: - Public
    // MARK: - Private
}
