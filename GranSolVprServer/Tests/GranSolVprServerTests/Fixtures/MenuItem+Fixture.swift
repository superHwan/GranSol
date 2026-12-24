@testable import GranSolVprServer

extension MenuItem {
    static func fixture(
        category: MenuCategory = .starter,
        name: String = "a name",
        spicy: Bool = false,
        price: Double = 1.11,
        stock: Int = 10
    ) -> MenuItem {
        MenuItem(
            category: category,
            name: name,
            spicy: spicy,
            price: price,
            stock: stock
        )
    }
}
