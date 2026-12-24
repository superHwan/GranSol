import Vapor

struct MenuItem: Content {
    let category: MenuCategory
    let name: String
    var spicy: Bool
    var price: Double
    var stock: Int = 50
    
    var id: UUID = UUID()
}
