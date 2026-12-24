//
//  InsufficientStockItem+Fixture.swift

@testable import GranSol
import Foundation

extension InsufficientStockItem {
    static func fixture(
        menuItemId: UUID = UUID(),
        name: String = "a name",
        availableStock: Int = 1
    ) -> InsufficientStockItem {
        InsufficientStockItem(
            menuItemId: menuItemId,
            name: name,
            availableStock: availableStock
        )
    }
}
