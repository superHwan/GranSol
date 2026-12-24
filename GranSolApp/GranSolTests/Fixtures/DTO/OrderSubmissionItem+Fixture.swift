//
//  OrderSubmissionItem+Fixture.swift

@testable import GranSol
import Foundation

extension OrderSubmissionItem {
    static func fixture(
        menuItemID: UUID = UUID(),
        quantity: Int = 1,
        name: String = "a name"
    ) -> OrderSubmissionItem {
        OrderSubmissionItem(
            menuItemID: menuItemID,
            quantity: quantity,
            name: name
        )
    }
}
