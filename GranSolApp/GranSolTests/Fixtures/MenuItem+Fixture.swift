//
//  MenuItem+Fixture.swift

@testable import GranSol
import Foundation

extension MenuItem {
    static func fixture(
        category: MenuCategory = .starter,
        name: String = "a name",
        spicy: Bool = false,
        price: Double = 1.11,
        stock: Int = Int.max,
        id: UUID = UUID()
    ) -> MenuItem {
        MenuItem(
            id: id,
            category: category,
            name: name,
            spicy: spicy,
            price: price,
            stock: stock
        )
    }
}
