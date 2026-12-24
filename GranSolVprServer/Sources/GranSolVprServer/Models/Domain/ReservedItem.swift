import Vapor

// 预留菜品
struct ReservedItem: Content {
    let menuItemID: UUID
    let quantity: Int
}
