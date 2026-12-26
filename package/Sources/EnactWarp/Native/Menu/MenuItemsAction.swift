//
//  MenuItemsAction.swift
//  EnactWarp
//
//  Created by JSilver on 12/25/26.
//

import Digit
import Foundation
import Warp

struct MenuItemsAction: EnactAction {
    enum Parameters: Int, ParameterSet {
        case bundleID
        
        // MARK: - Property
        var declared: Parameter {
            switch self {
            case .bundleID:
                Parameter(name: "bundle_id")
            }
        }
        
        // MARK: - Initializer
        // MARK: - Public
        // MARK: - Private
    }
    
    // MARK: - Property
    static let operations: Set<Digit.Operation> = [.listMenu]
    
    // MARK: - Initializer
    // MARK: - Public
    func act(_ invocation: Invocation<Self>, in environment: EnactEnvironment) async throws -> Warp.Value {
        let items = try await environment.device.run(ListMenuOperator(bundleID: try invocation.text(.bundleID)))
        
        return .array(try items.map(value))
    }
    
    // MARK: - Private
    private func value(of item: MenuItem) throws -> Warp.Value {
        try .holding(
            [
                (name: "path", value: .array(item.path.map(Warp.Value.string))),
                (name: "enabled", value: .bool(item.isEnabled)),
                (name: "mark", value: .text(item.mark))
            ],
            named: EnactVocabulary.menuItemType
        )
    }
}
