//
//  OrderItem+Fixture.swift

@testable import GranSol

extension OrderItem {
    static func fixture(
        item: MenuItem = .fixture(),
        quantity: Int = 1
    ) -> OrderItem {
        OrderItem(item: item, quantity: quantity)
    }
}
