//
//  JournalTests.swift
//  EnactTests
//
//  Created by JSilver on 10/31/26.
//

@testable import Digit
@testable import Enact
@testable import EnactWarp
import Foundation
import Testing
import Warp

@Suite("A journal records what the scenario's statements did")
struct JournalTests {
    // MARK: - Property
    // MARK: - Initializer
    // MARK: - Test
    @Test("a run that reaches the end is completed with what it returned, each statement under its name and the qualified name of the verb it called")
    func aRunThatEndsIsCompleted() async throws {
        // Given
        let sut = try DeviceStage()
        
        // When
        let report = try await sut.report(scenarioFile("""
        returns: String
        failing: anything
        body:
          - let: greet
            value: { call: { procedure: type_text, arguments: { text: hi } } }
          - let: said
            value: hello
        result: { ref: said }
        """))
        
        // Then
        #expect(report.outcome == .completed)
        #expect(report.result == ReportedValue(.string("hello"), enums: []))
        #expect(report.steps.map(\.path) == ["greet", "said"])
        #expect(report.steps.map(\.kind) == ["Enact.type_text", nil])
        #expect(report.steps.map(\.status) == [.ok, .ok])
        #expect(report.failures.isEmpty)
    }
    
    @Test("a value of an enum is written as its case, holding what it carries, wherever it stands")
    func aCaseIsWrittenAsItsCase() async throws {
        // Given
        let sut = try DeviceStage()
        
        // When
        let report = try await sut.report(scenarioFile("""
        returns: Array<Enact.Direction>
        body:
          - let: way
            type: Enact.Direction
            value: { case: up }
        result: [ { ref: way }, { case: left } ]
        """))
        
        // Then
        #expect(report.result?.description == #"[{"up":{}},{"left":{}}]"#)
        #expect(report.steps.first?.returned?.description == #"{"up":{}}"#)
    }
    
    @Test("a procedure's statements stand under the statement that called it")
    func aCallsChildrenWearItsAddress() async throws {
        // Given
        let sut = try DeviceStage()
        
        // When
        let report = try await sut.report("""
        uses: [Enact]
        procedures:
          main:
            access: public
            failing: anything
            body:
              - let: login
                value: { call: { procedure: signIn } }
          signIn:
            failing: anything
            body:
              - let: name
                value: { call: { procedure: type_text, arguments: { text: me } } }
        """)
        
        // Then
        #expect(report.steps.map(\.path) == ["login"])
        #expect(report.steps.first?.kind == "signIn")
        #expect(report.steps.first?.steps?.map(\.path) == ["login/name"])
    }
    
    @Test("a failure is charged where it happened, not where it passed through")
    func aFailureIsChargedWhereItHappened() async throws {
        // Given
        let sut = try DeviceStage()
        
        // When
        let report = try await sut.report("""
        uses: [Enact]
        procedures:
          main:
            access: public
            failing: anything
            body:
              - let: login
                value: { call: { procedure: signIn } }
          signIn:
            failing: anything
            body:
              - let: wait
                value: { call: { procedure: sleep, arguments: { sec: -1, because: never } } }
        """)
        
        // Then
        #expect(report.outcome == .aborted)
        #expect(report.failures == ["login/wait"])
        #expect(report.steps.first?.status == .failed)
        #expect(report.steps.first?.steps?.first?.failure?.kind == .argumentRefused)
        #expect(report.detail?.hasPrefix("argument_refused") == true)
    }
    
    @Test("a catch gives the charge back, and the record of what failed stays")
    func aCatchGivesTheChargeBack() async throws {
        // Given
        let sut = try DeviceStage()
        
        // When
        let report = try await sut.report(scenarioFile("""
        failing: anything
        body:
          - let: tried
            value:
              try:
                body:
                  - let: wait
                    value: { call: { procedure: sleep, arguments: { sec: -1, because: never } } }
                catch:
                  - let: noted
                    value: 1
        """))
        
        // Then
        #expect(report.outcome == .completed)
        #expect(report.failures.isEmpty)
        #expect(report.steps.first?.rescued == true)
        #expect(report.steps.first?.steps?.first?.status == .failed)
    }
    
    @Test("a repeat's rounds each hold the statements that ran in them")
    func aRepeatKeepsItsRounds() async throws {
        // Given
        let sut = try DeviceStage()
        
        // When
        let report = try await sut.report(scenarioFile("""
        failing: anything
        body:
          - let: settled
            value:
              call:
                procedure: repeat
                arguments:
                  timeout: 5
                  body: { closure: { returns: Int, body: [ { let: shown, value: 1 } ], result: { ref: shown } } }
                  until: { closure: { parameters: [ n: Int ], result: true } }
        """))
        
        // Then
        let rounds = try #require(report.steps.first?.rounds)
        
        #expect(report.steps.first?.kind == "Enact.repeat")
        #expect(rounds.map(\.index) == [0])
        #expect(rounds.first?.steps.map(\.path) == ["settled/shown"])
    }
    
    @Test("the run's failure kinds read from what Warp failed with", arguments: [
        ("{ abort: { format: no way, with: {} } }", StepFailure.Kind.aborted),
        ("{ as: { of: { ref: held }, type: Int } }", StepFailure.Kind.referenceUnfit),
        ("{ ref: \"list[9]\" }", StepFailure.Kind.referenceUnfit),
        ("{ of: 1, divided_by: { ref: zero } }", StepFailure.Kind.argumentRefused)
    ])
    func aWarpFailureHasItsKind(_ expression: String, _ kind: StepFailure.Kind) async throws {
        // Given
        let sut = try DeviceStage()
        
        // When
        let report = try await sut.report(scenarioFile("""
        failing: anything
        body:
          - let: held
            type: Any
            value: text
          - var: list
            type: Array<Int>
            value: [1]
          - var: zero
            type: Int
            value: 0
          - value: \(expression)
        """))
        
        // Then
        #expect(report.outcome == .aborted)
        #expect(report.steps.last?.failure?.kind == kind)
    }
    
    @Test("a reference to nothing and a calculation with no answer pass a try, and end the run under their kinds", arguments: [
        ("{ ref: \"list[9]\" }", "reference_unfit"),
        ("{ of: 1, divided_by: { ref: zero } }", "argument_refused")
    ])
    func aMistakeOfTheScenarioPassesATry(_ expression: String, _ kind: String) async throws {
        // Given
        let sut = try DeviceStage()
        
        // When
        let report = try await sut.report(scenarioFile("""
        failing: anything
        body:
          - var: list
            type: Array<Int>
            value: [1]
          - var: zero
            type: Int
            value: 0
          - let: tried
            value:
              try:
                body:
                  - value: { call: { procedure: type_text, arguments: { text: hi } } }
                  - value: \(expression)
                catch: [ { let: noted, value: 1 } ]
        """))
        
        // Then
        #expect(report.outcome == .aborted)
        #expect(report.detail?.hasPrefix(kind) == true, "\(report.detail ?? "")")
        #expect(report.steps.last?.rescued != true)
    }
    
    @Test("a refused cast is cast_refused to the catch that takes it and to what a procedure declares, and reference_unfit in the report")
    func aCastIsNamedByTheLanguageInAScenario() async throws {
        // Given
        let sut = try DeviceStage()
        
        // When
        let report = try await sut.report("""
        uses: [Enact]
        procedures:
          main:
            access: public
            returns: String
            body:
              - var: kind
                type: String
                value: none
              - let: tried
                value:
                  try:
                    body: [ { let: number, value: { call: { procedure: number } } } ]
                    catch: [ { set: kind, value: { ref: tried.type } } ]
            result: { ref: kind }
          number:
            returns: Int
            failing: [cast_refused]
            body:
              - let: held
                type: Any
                value: text
            result: { as: { of: { ref: held }, type: Int } }
        """)
        
        // Then
        let number = report.steps.first { step in step.path == "tried" }?.steps?.first
        
        #expect(report.outcome == .completed, "\(report.detail ?? "")")
        #expect(report.result == ReportedValue(.string("cast_refused"), enums: []))
        #expect(number?.steps?.last?.failure?.kind == .referenceUnfit, "\(report.steps)")
    }
    
    @Test("the stream says what is happening while it happens")
    func theStreamSaysWhatHappens() async throws {
        // Given
        let sut = try DeviceStage()
        let heard = Heard()
        
        // When
        _ = try await sut.report(
            scenarioFile("""
            body:
              - let: one
                value: 1
            """),
            sink: { event in heard.append("\(event.event) \(event.path ?? "")") }
        )
        
        // Then
        #expect(heard.events == ["run_begin ", "step_begin one", "step_end one", "run_end "])
    }
    
    @Test("a statement's kind is the procedure it called, and not one its arguments called")
    func anArgumentsCallIsNotTheKind() async throws {
        // Given
        let sut = try DeviceStage()
        
        // When
        let report = try await sut.report("""
        uses: [Enact]
        procedures:
          main:
            access: public
            failing: anything
            body:
              - let: typed
                value: { call: { procedure: type_text, arguments: { text: { call: { procedure: word } } } } }
          word:
            const: true
            isolated: true
            returns: String
            body:
              - let: written
                value: hi
            result: { ref: written }
        """)
        
        // Then
        #expect(report.steps.map(\.kind) == ["Enact.type_text"])
        #expect(report.steps.first?.steps?.map(\.path) == ["typed/written"])
    }
    
    @Test("a return that only says a value is in neither the stream nor the report")
    func aSaidValueIsInNeither() async throws {
        // Given
        let sut = try DeviceStage()
        let heard = Heard()
        
        // When
        let report = try await sut.report(
            scenarioFile("""
            returns: Int
            body:
              - let: one
                value: 1
            result: { ref: one }
            """),
            sink: { event in heard.append("\(event.event) \(event.path ?? "")") }
        )
        
        // Then
        #expect(heard.events == ["run_begin ", "step_begin one", "step_end one", "run_end "])
        #expect(report.steps.map(\.path) == ["one"])
    }
    
    @Test("a statement begins in the stream before the statements under it")
    func aStatementBeginsBeforeWhatItHolds() async throws {
        // Given
        let sut = try DeviceStage()
        let heard = Heard()
        
        // When
        _ = try await sut.report(
            scenarioFile("""
            body:
              - value:
                  cases:
                    - when: true
                      then: [ { let: inside, value: 1 } ]
            """),
            sink: { event in heard.append("\(event.event) \(event.path ?? "")") }
        )
        
        // Then
        #expect(heard.events == [
            "run_begin ", "step_begin [0]", "step_begin [0]/inside", "step_end [0]/inside", "step_end [0]", "run_end "
        ])
    }
    
    @Test("a statement a continue leaves is ok, in every round")
    func whatAContinueLeavesIsOk() async throws {
        // Given
        let sut = try DeviceStage()
        let heard = Heard()
        
        // When
        let report = try await sut.report(
            scenarioFile("""
            body:
              - let: walk
                value:
                  each:
                    of: [ 1, 2 ]
                    as: one
                    body:
                      - value:
                          cases:
                            - when: true
                              then: [ { let: inside, value: 1 }, { value: { continue: null } } ]
            """),
            sink: { event in
                guard event.event == "step_end", event.path?.hasSuffix("/walk/[1]") == true else { return }
                
                heard.append(event.status ?? "")
            }
        )
        
        // Then
        #expect(report.outcome == .completed)
        #expect(heard.events == ["ok", "ok"])
    }
    
    // MARK: - Public
    // MARK: - Private
}
