//
//  TypedTextTests.swift
//  DigitTests
//
//  Created by JSilver on 12/23/26.
//

@testable import Digit
import Foundation
import Testing

@Suite("Keys typed in a row come to the text the keyboard composes")
struct TypedTextTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("jamo compose into syllables, and a vowel takes the consonant before it", arguments: [
        ("ㅎㅏㄴㄱㅡㄹ", "한글"), ("ㅇㅏㄴㄴㅕㅇ", "안녕"), ("ㄱㅏㅂㅅ", "값"), ("ㄱㅏㅂㅅㅣ", "갑시"), ("ㅗㅏ", "ㅘ"), ("ㅇㅗㅏ", "와"),
        ("ㅋㅋㅋ", "ㅋㅋㅋ"), ("ㅎㅏㅃㅏ", "하빠"), ("ㅇㅡㅣㅅㅏ", "의사"), ("hi ㅎㅏ1", "hi 하1"), ("ㅏㄱ", "ㅏㄱ")
    ])
    func jamoCompose(_ keys: String, _ text: String) {
        // Given
        var sut = TypedText()
        
        // When
        for key in keys { sut.append(key) }
        
        // Then
        #expect(sut.text == text)
    }
    
    @Test("a delete takes back a jamo of the run and composes it anew, and whole characters before the run", arguments: [
        ("ㅎㅏㄴㄱㅡㄹ", ["한그", "한ㄱ", "한", "하", "ㅎ", "", ""]), ("ㄱㅏㄱㅏ", ["각", "가", "ㄱ", ""]), ("ㅎㅏㄴ ", ["한", "", ""])
    ])
    func deleteTakesBack(_ keys: String, _ texts: [String]) {
        // Given
        var sut = TypedText()
        
        for key in keys { sut.append(key) }
        
        // When
        let left = texts.map { _ in
            sut.delete()
            
            return sut.text
        }
        
        // Then
        #expect(left == texts)
        #expect(sut.isEmpty)
    }
    
    @Test("a run ended by switching the keyboard is taken back whole, and a jamo after it that it would join is not typed again")
    func committedRunIsWhole() {
        // Given
        var taken = TypedText()
        var joined = TypedText()
        
        for key in "ㅎㅏㄴ" { taken.append(key) }
        for key in "ㄱㅏ" { joined.append(key) }
        
        // When
        taken.commit()
        taken.delete()
        joined.commit()
        joined.append("ㄱ")
        
        // Then
        #expect(taken.isEmpty)
        #expect(joined.text == "가ㄱ")
        #expect(!joined.isRetypable)
    }
    
    // MARK: - Public
    // MARK: - Private
}
