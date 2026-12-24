//
//  MenuItem+JSONFixture.swift

@testable import GranSol
import Foundation

extension MenuItem {
    static func jsonFixture(
        id: UUID = UUID(),
        category: MenuCategory = .starter,
        name: String = "a name",
        spicy: Bool = false,
        price: Double = 1.11,
        stock: Int = 100
    ) -> String {
        return """
            {
                "id": "\(id)",
                "name": "\(name)",
                "category": "\(category.rawValue)",
                "spicy": \(spicy),
                "price": \(price),
                "stock": \(stock)
            }
            """
    }
}

