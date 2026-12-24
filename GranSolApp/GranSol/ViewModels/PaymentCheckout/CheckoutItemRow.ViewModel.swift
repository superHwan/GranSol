import Foundation

extension CheckoutItemRow {
    struct ViewModel {
        let name: String
        let price: String
        let itemCount: String
        
        init(orderItem: OrderItem) {
            self.name = orderItem.item.name
            self.price = String(format: "¥%.1f", orderItem.item.price)
            self.itemCount = "×\(orderItem.quantity)"
        }
    }
}
