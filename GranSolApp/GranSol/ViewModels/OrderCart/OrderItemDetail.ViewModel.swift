import Combine
import Foundation

extension OrderItemDetail {
    @MainActor
    class ViewModel: ObservableObject {
        @Published private(set) var quantity: Int
        @Published private(set) var priceText: String
        
        let menuItem: MenuItem
        let menuName: String
        
        private let orderController: OrderController
        
        private var cancellables = Set<AnyCancellable>()
        
        init(orderItem: OrderItem,
             orderController: OrderController
        ) {
            self.orderController = orderController
            self.priceText = String(format: "¥%.1f", orderItem.subTotal)
            
            self.quantity = orderItem.quantity
            self.menuItem = orderItem.item
            self.menuName = menuItem.name
            
            orderController.$order
                .sink { [weak self] order in
                    guard let self else { return }
                    
                    guard let targetOrderItem = order.items.first(where: {
                        $0.id == orderItem.id
                    }) else {
                        return
                    }
                    self.priceText = String(format: "¥%.1f", targetOrderItem.subTotal)
                    self.quantity = targetOrderItem.quantity
                }
                .store(in: &cancellables)
        }
        
        func increaseQuantity() {
            orderController
                .adjustQuantity(for: menuItem, delta: 1)
        }
        
        func decreaseQuantity() {
            orderController
                .adjustQuantity(for: menuItem, delta: -1)
        }
    }
}
