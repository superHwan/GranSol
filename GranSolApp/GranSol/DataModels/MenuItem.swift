//
//  MenuItem.swift

import Foundation

struct MenuItem: Identifiable {
    let id: UUID
    let category: MenuCategory
    let name: String
    var spicy: Bool
    var price: Double
    let stock: Int
    
    init(id: UUID, category: MenuCategory, name: String, spicy: Bool, price: Double, stock: Int) {
        self.category = category
        self.name = name
        self.spicy = spicy
        self.price = price
        self.stock = stock
        self.id = id
    }
}

extension MenuItem: Equatable {}
extension MenuItem: Hashable {
    func hash(into hasher: inout Hasher) {
        hasher.combine(self.id)
    }
}

extension MenuItem: Codable {
    enum CodingKeys: CodingKey {
        case id, category, name, spicy, price, stock
    }
    
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.name = try container.decode(String.self, forKey: .name)
        self.spicy = try container.decode(Bool.self, forKey: .spicy)
        self.price = try container.decode(Double.self, forKey: .price)
        self.category = try container.decode(MenuCategory.self, forKey: .category)
        self.stock = try container.decode(Int.self, forKey: .stock)
        self.id = try container.decode(UUID.self, forKey: .id)
    }
    
    func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(category, forKey: .category)
        try container.encode(name, forKey: .name)
        try container.encode(spicy, forKey: .spicy)
        try container.encode(price, forKey: .price)
        try container.encode(id, forKey: .id)
        // stock - 以 Vapor 为准
    }
}
