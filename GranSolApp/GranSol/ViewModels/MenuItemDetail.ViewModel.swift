//
//  MenuItemDetail.ViewModel.swift
import Foundation
import Combine

extension MenuItemDetail {
    @MainActor
    class ViewModel: ObservableObject {
        
        let name: String
        let spicy: String?
        
        @Published
        private(set) var preQuantity = 1
        
        var previewTotalPrice: Double {
            item.price * Double(preQuantity)
        }

        var previewTotalPriceText: String {
            String(format: "¥%.1f", previewTotalPrice)
        }

        
        let plusButtonSystemImageName = "plus.circle.fill"
        let minusButtonSystemImageName = "minus.circle"
        
        private let orderController: OrderController
        private let item: MenuItem
        
        init(
            item: MenuItem,
            orderController: OrderController
        ) {
            self.item = item
            
            self.name = item.name
            self.spicy = item.spicy ? "辣" : .none
            self.orderController = orderController
        }
        
        func increaseQuantity() {
            guard preQuantity < item.stock else { return }
            preQuantity += 1
        }
        
        func decreaseQuantity() {
            guard preQuantity > 1 else { return }
            preQuantity -= 1
        }
        
        func addItemToOrder() {
            orderController.addToOrder(item: item, quantity: preQuantity)
        }
    }
}
