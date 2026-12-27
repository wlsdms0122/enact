//
//  StopAddressTests.swift
//  EnactTests
//
//  Created by JSilver on 12/24/26.
//

@testable import Digit
@testable import Enact
@testable import EnactWarp
import Foundation
import Testing
import Warp

@Suite("Every address a run records is one a stop takes, and the stop ends the run there")
struct StopAddressTests {
    /// Scenarios run from the one that declares `Main`, and every address the
    /// run records.
    struct Flow: Sendable, CustomTestStringConvertible {
        // MARK: - Property
        let testDescription: String
        let addresses: Set<String>
        let texts: [String]
        
        // MARK: - Initializer
        init(_ description: String, addresses: Set<String>, _ texts: String...) {
            self.testDescription = description
            self.addresses = addresses
            self.texts = texts
        }
        
        // MARK: - Public
        // MARK: - Private
    }
    
    /// A step event, and how many operations the device had performed by then.
    private struct Moment: Sendable {
        // MARK: - Property
        let event: String
        let path: String
        let status: String?
        let performed: Int
        
        // MARK: - Initializer
        // MARK: - Public
        // MARK: - Private
    }
    
    private final class Moments: @unchecked Sendable {
        // MARK: - Property
        var all: [Moment] { lock.withLock { heard } }
        
        private let lock = NSLock()
        private var heard: [Moment] = []
        
        // MARK: - Initializer
        // MARK: - Public
        func append(_ moment: Moment) {
            lock.withLock { heard.append(moment) }
        }
        
        // MARK: - Private
    }
    
    private struct Passage {
        // MARK: - Property
        let report: Report
        let moments: [Moment]
        let performed: Int
        
        // MARK: - Initializer
        // MARK: - Public
        // MARK: - Private
    }
    
    // MARK: - Property
    private static let press = "{ call: { procedure: type_text, arguments: { text: a } } }"
    
    private static let flows = [
        Flow(
            "a closure handed to a procedure",
            addresses: ["go", "go/attempt", "go/attempt/pay", "after"],
            """
            name: Main
            uses: [Enact]
            procedures:
              main:
                access: public
                failing: anything
                body:
                  - let: go
                    value: { call: { procedure: retry, arguments: [ { closure: { body: [ { let: pay, value: \(press) } ], result: 1 } } ] } }
                  - let: after
                    value: \(press)
              retry:
                parameters:
                  - attempting: "() throws -> Int"
                returns: Int
                failing: anything
                body:
                  - let: attempt
                    value: { call: { procedure: { ref: attempting } } }
                result: { ref: attempt }
            """
        ),
        Flow(
            "a closure a let holds",
            addresses: ["step", "later", "later/pay", "after"],
            """
            name: Main
            uses: [Enact]
            procedures:
              main:
                access: public
                failing: anything
                body:
                  - let: step
                    value: { closure: { returns: Int, failing: anything, body: [ { let: pay, value: \(press) } ], result: 1 } }
                  - let: later
                    value: { call: { procedure: { ref: step } } }
                  - let: after
                    value: \(press)
            """
        ),
        Flow(
            "a closure called by a closure handed on",
            addresses: ["go", "go/pass", "go/pass/attempt", "go/pass/attempt/inner", "go/pass/attempt/inner/pay"],
            """
            name: Main
            uses: [Enact]
            procedures:
              main:
                access: public
                failing: anything
                body:
                  - let: go
                    value: { call: { procedure: outer, arguments: [ { closure: { body: [ { let: pay, value: \(press) } ], result: 1 } } ] } }
              outer:
                parameters:
                  - work: "() throws -> Int"
                failing: anything
                body:
                  - let: pass
                    value: { call: { procedure: retry, arguments: [ { closure: { body: [ { let: inner, value: { call: { procedure: { ref: work } } } } ], result: 1 } } ] } }
              retry:
                parameters:
                  - attempting: "() throws -> Int"
                returns: Int
                failing: anything
                body:
                  - let: attempt
                    value: { call: { procedure: { ref: attempting } } }
                result: { ref: attempt }
            """
        ),
        Flow(
            "every arm of cases",
            addresses: [
                "first", "first/[0]", "first/[0]/one",
                "second", "second/[0]", "second/[0]/[0]", "second/[0]/[0]/two",
                "third", "third/[0]", "third/[0]/[0]", "third/[0]/[0]/three"
            ],
            """
            name: Main
            uses: [Enact]
            procedures:
              main:
                access: public
                failing: anything
                body:
                  - let: first
                    value: { call: { procedure: pick, arguments: [ 1 ] } }
                  - let: second
                    value: { call: { procedure: pick, arguments: [ 2 ] } }
                  - let: third
                    value: { call: { procedure: pick, arguments: [ 3 ] } }
              pick:
                parameters:
                  - n: Int
                failing: anything
                body:
                  - value:
                      cases:
                        - when: { of: { ref: n }, is: 1 }
                          then: [ { let: one, value: \(press) } ]
                        - when: { of: { ref: n }, is: 2 }
                          then: [ { let: two, value: \(press) } ]
                        - else: [ { let: three, value: \(press) } ]
            """
        ),
        Flow(
            "every arm of a switch and an unwrap",
            addresses: [
                "first", "first/[0]", "first/[0]/one", "first/held", "first/held/some",
                "second", "second/[0]", "second/[0]/other", "second/held", "second/held/none"
            ],
            """
            name: Main
            uses: [Enact]
            types:
              Way: { enum: { left: {}, right: {} } }
            procedures:
              main:
                access: public
                failing: anything
                body:
                  - let: first
                    value: { call: { procedure: turn, arguments: [ { case: left }, 1 ] } }
                  - let: second
                    value: { call: { procedure: turn, arguments: [ { case: right }, null ] } }
              turn:
                parameters:
                  - way: Way
                  - count: Int?
                failing: anything
                body:
                  - value:
                      switch:
                        of: { ref: way }
                        cases: { left: { then: [ { let: one, value: \(press) } ] } }
                        default: [ { let: other, value: \(press) } ]
                  - let: held
                    value:
                      unwrap:
                        of: { ref: count }
                        then: [ { let: some, value: \(press) } ]
                        else: [ { let: none, value: \(press) } ]
            """
        ),
        Flow(
            "a closure an unwrap names while its then runs",
            addresses: ["go", "go/held", "go/held/ran", "go/held/ran/pay", "after"],
            """
            name: Main
            uses: [Enact]
            procedures:
              main:
                access: public
                failing: anything
                body:
                  - let: go
                    value: { call: { procedure: run, arguments: [ { closure: { returns: Int, failing: anything, body: [ { let: pay, value: \(press) } ], result: 1 } } ] } }
                  - let: after
                    value: \(press)
              run:
                parameters:
                  - work: "(() throws -> Int)?"
                failing: anything
                body:
                  - let: held
                    value:
                      unwrap:
                        of: { ref: work }
                        then: [ { let: ran, value: { call: { procedure: { ref: held } } } } ]
            """
        ),
        Flow(
            "a closure an unwrap with no then names for the statements after it",
            addresses: ["go", "go/held", "go/ran", "go/ran/pay", "after"],
            """
            name: Main
            uses: [Enact]
            procedures:
              main:
                access: public
                failing: anything
                body:
                  - let: go
                    value: { call: { procedure: run, arguments: [ { closure: { returns: Int, failing: anything, body: [ { let: pay, value: \(press) } ], result: 1 } } ] } }
                  - let: after
                    value: \(press)
              run:
                parameters:
                  - work: "(() throws -> Int)?"
                failing: anything
                body:
                  - let: held
                    value: { unwrap: { of: { ref: work }, else: [ { value: { return: null } } ] } }
                  - let: ran
                    value: { call: { procedure: { ref: held } } }
            """
        ),
        Flow(
            "a procedure of a type the scenario declares",
            addresses: ["cart", "paid", "paid/press", "after"],
            """
            name: Main
            uses: [Enact]
            types:
              Cart:
                struct: { count: Int }
                procedures:
                  pay:
                    parameters:
                      - of: Cart
                    failing: anything
                    body:
                      - let: press
                        value: \(press)
            procedures:
              main:
                access: public
                failing: anything
                body:
                  - let: cart
                    type: Cart
                    value: { struct: { count: 1 } }
                  - let: paid
                    value: { call: { procedure: Cart.pay, arguments: [ { ref: cart } ] } }
                  - let: after
                    value: \(press)
            """
        ),
        Flow(
            "each",
            addresses: ["[0]", "[0]/one", "[0]/walk", "[0]/walk/one", "[0]/walk/press", "after"],
            """
            name: Main
            uses: [Enact]
            procedures:
              main:
                access: public
                failing: anything
                body:
                  - let: walk
                    value: { each: { of: [ 1, 2 ], as: one, body: [ { let: press, value: \(press) } ] } }
                  - let: after
                    value: \(press)
            """
        ),
        Flow(
            "a result that calls",
            addresses: ["login", "login/name", "login/[1]", "login/[1]/made", "pay"],
            """
            name: Main
            uses: [Enact]
            procedures:
              main:
                access: public
                failing: anything
                body:
                  - let: login
                    value: { call: { procedure: signIn } }
                  - let: pay
                    value: \(press)
              signIn:
                returns: Int
                failing: anything
                body:
                  - let: name
                    value: \(press)
                result: { call: { procedure: token } }
              token:
                returns: Int
                failing: anything
                body:
                  - let: made
                    value: \(press)
                result: 2
            """
        ),
        Flow(
            "a try and its catch",
            addresses: ["tried", "tried/wait", "tried/noted", "after"],
            """
            name: Main
            uses: [Enact]
            procedures:
              main:
                access: public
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
                            value: \(press)
                  - let: after
                    value: \(press)
            """
        ),
        Flow(
            "the closures of a repeat",
            addresses: ["settled", "settled/shown", "settled/checked", "after"],
            """
            name: Main
            uses: [Enact]
            procedures:
              main:
                access: public
                failing: anything
                body:
                  - let: settled
                    value:
                      call:
                        procedure: repeat
                        arguments:
                          timeout: 5
                          body: { closure: { returns: Int, body: [ { let: shown, value: \(press) } ], result: 1 } }
                          until: { closure: { parameters: [ n: Int ], body: [ { let: checked, value: 1 } ], result: true } }
                  - let: after
                    value: \(press)
            """
        ),
        Flow(
            "a closure of one statement called once for each element",
            addresses: ["list", "kept", "kept/[0]", "kept/[0]/floor", "kept/[0]/[1]", "after"],
            """
            name: Main
            uses: [Enact]
            procedures:
              main:
                access: public
                failing: anything
                body:
                  - var: list
                    type: Array<Int>
                    value: [ 1, 2 ]
                  - let: kept
                    value: { of: { ref: list }, filter: { closure: { parameters: [ n: Int ], result: { call: { procedure: isBig, arguments: [ { ref: n } ] } } } } }
                  - let: after
                    value: \(press)
              isBig:
                const: true
                isolated: true
                parameters:
                  - n: Int
                returns: Bool
                body:
                  - let: floor
                    value: 1
                result: { of: { ref: n }, greater_than: { ref: floor } }
            """
        ),
        Flow(
            "a loop a break leaves",
            addresses: ["tries", "tries/press", "after"],
            """
            name: Main
            uses: [Enact]
            procedures:
              main:
                access: public
                failing: anything
                body:
                  - let: tries
                    value: { loop: { while: true, body: [ { let: press, value: \(press) }, { value: { break: null } } ] } }
                  - let: after
                    value: \(press)
            """
        ),
        Flow(
            "a parameter with a default",
            addresses: ["go", "go/app", "go/[1]"],
            """
            name: Main
            uses: [Enact]
            procedures:
              main:
                access: public
                failing: anything
                body:
                  - let: go
                    value: { call: { procedure: send, arguments: { text: a } } }
              send:
                parameters:
                  - text: String
                  - app: { type: String, default: b }
                failing: anything
                body:
                  - value: { call: { procedure: type_text, arguments: { text: { ref: text } } } }
            """
        ),
        Flow(
            "another scenario",
            addresses: ["signIn", "signIn/name", "after"],
            """
            name: Main
            uses: [Enact, Login]
            procedures:
              main:
                access: public
                failing: anything
                body:
                  - let: signIn
                    value: { call: { procedure: Login.main } }
                  - let: after
                    value: \(press)
            """,
            """
            name: Login
            uses: [Enact]
            procedures:
              main:
                access: public
                failing: anything
                body:
                  - let: name
                    value: \(press)
            """
        )
    ]
    
    /// Scenarios keeping a closure where the tree does not follow it.
    private static let unfollowed = [
        Flow(
            "a closure a variable holds",
            addresses: [],
            """
            name: Main
            uses: [Enact]
            procedures:
              main:
                access: public
                failing: anything
                body:
                  - var: step
                    value: { closure: { returns: Int, failing: anything, body: [ { let: pay, value: \(press) } ], result: 1 } }
                  - let: later
                    value: { call: { procedure: { ref: step } } }
            """
        ),
        Flow(
            "a closure inside a value",
            addresses: [],
            """
            name: Main
            uses: [Enact]
            procedures:
              main:
                access: public
                failing: anything
                body:
                  - let: step
                    value: [ { closure: { returns: Int, failing: anything, body: [ { let: pay, value: \(press) } ], result: 1 } } ]
                  - let: later
                    value: { call: { procedure: { ref: "step[0]" } } }
            """
        )
    ]
    
    // MARK: - Initializer
    // MARK: - Test
    @Test("a stop before or at each address a run records ends it with what the device had done by then", arguments: flows)
    func everyRecordedAddressStops(_ flow: Flow) async throws {
        // Given
        let scenario = try await built(flow)
        let sut = try #require(scenario.entry).statements
        
        // When
        let whole = try await passage(of: scenario)
        let begun = whole.moments.filter { moment in moment.event == "step_begin" }
        
        // Then
        #expect(whole.report.outcome == .completed, "\(whole.report.detail ?? "")")
        #expect(Set(begun.map(\.path)) == flow.addresses)
        #expect(Set(paths(of: whole.report.steps)) == flow.addresses)
        
        for (position, path) in flow.addresses.sorted().compactMap({ path in
            begun.firstIndex { moment in moment.path == path }.map { position in (position, path) }
        }) {
            #expect(sut.contains(StatementAddress(path.components(separatedBy: "/"))), "\(path)")
            
            let before = try await passage(of: scenario, stop: .before(path))
            
            #expect(before.report.outcome == .completed, "before \(path)")
            #expect(before.report.stop?.reached == true, "before \(path)")
            #expect(before.report.failures.isEmpty, "before \(path)")
            #expect(before.performed == begun[position].performed, "before \(path)")
            #expect(
                before.moments.filter { moment in moment.event == "step_begin" }.map(\.path) == begun.prefix(position).map(\.path),
                "before \(path)"
            )
            
            // A statement that only ever failed never completed, so no stop at
            // it is reached.
            guard let end = whole.moments.first(where: { moment in
                moment.event == "step_end" && moment.path == path && moment.status == "ok"
            })
            else { continue }
            
            let after = try await passage(of: scenario, stop: .after(path))
            
            #expect(after.report.outcome == .completed, "at \(path)")
            #expect(after.report.stop?.reached == true, "at \(path)")
            #expect(after.report.failures.isEmpty, "at \(path)")
            #expect(after.performed == end.performed, "at \(path)")
        }
    }
    
    @Test(
        "a statement of a closure whose call is not known has no address a stop takes, and none is offered",
        arguments: unfollowed, ["later/pay", "step/pay", "pay"]
    )
    func aClosureNotFollowedIsRefused(_ flow: Flow, _ address: String) async throws {
        // Given
        let scenario = try await built(flow)
        
        // When
        let sut = try await passage(of: scenario, stop: .before(address))
        
        // Then
        #expect(sut.report.refused == .stopUnknown)
        #expect(sut.report.detail?.contains("Statements named") == false, "\(sut.report.detail ?? "")")
        #expect(sut.performed == 0)
    }
    
    @Test("a closure's address where it is written is refused with the one where it is called")
    func aClosureIsOfferedWhereItIsCalled() async throws {
        // Given
        let scenario = try await built(try #require(Self.flows.first))
        
        // When
        let sut = try await passage(of: scenario, stop: .before("go/pay"))
        
        // Then
        #expect(sut.report.refused == .stopUnknown)
        #expect(sut.report.detail?.hasSuffix("Statements named 'pay': go/attempt/pay") == true, "\(sut.report.detail ?? "")")
        #expect(sut.performed == 0)
    }
    
    // MARK: - Public
    // MARK: - Private
    private func built(_ flow: Flow) async throws -> Scenario {
        let directory = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
            .appendingPathComponent("enact-flow-\(UUID().uuidString)", isDirectory: true)
        
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        
        for (position, text) in flow.texts.enumerated() {
            try text.write(to: directory.appendingPathComponent("\(position).yaml"), atomically: true, encoding: .utf8)
        }
        
        return try await Engine().check(.named("Main"), store: SearchPathStore(roots: [directory]))
    }
    
    private func passage(of scenario: Scenario, stop: StopPoint? = nil) async throws -> Passage {
        let stage = try DeviceStage()
        let entry = try #require(scenario.entry)
        let moments = Moments()
        
        defer { try? FileManager.default.removeItem(at: stage.directory) }
        
        let report = await ScenarioRunner(vocabulary: try EnactVocabulary.shipped.get()).run(
            scenario.image,
            entry: entry.name,
            scenario: scenario.name,
            statements: entry.statements,
            device: stage.environment.device,
            lock: DeviceLock(directory: stage.directory.appendingPathComponent("run-lock")),
            outputDirectory: stage.environment.outputDirectory,
            stop: stop,
            sink: { event in
                guard let path = event.path else { return }
                
                moments.append(
                    Moment(event: event.event, path: path, status: event.status, performed: stage.backend.performed.count)
                )
            }
        )
        
        return Passage(report: report, moments: moments.all, performed: stage.backend.performed.count)
    }
    
    /// Every address in the steps, at any depth.
    private func paths(of steps: [StepReport]) -> [String] {
        steps.flatMap { step in
            [step.path]
                + paths(of: step.steps ?? [])
                + (step.rounds ?? []).flatMap { round in paths(of: round.steps) }
        }
    }
}
