//
//  OrderButton.ViewModel.swift
// reset 测试部分位于 OrderControllerTests

import Combine
import Foundation
import SwiftUI

extension OrderButton {
    @MainActor
    class ViewModel: ObservableObject {
        @Published private(set) var itemsCount = 0
        
        private let orderController: OrderController
        private var cancellables = Set<AnyCancellable>()
        
        @Published private(set) var showingOrderButton = false
        
        // 左侧栏
        @Published private(set) var showingOrderItems = false // OrderItemsSheet 的呈现与否
        @Published private(set) var priceText = "¥0.0"
        
        
        // 右侧栏
        let checkoutBoxText = "结算"
        
        init(orderController: OrderController) {
            self.orderController = orderController
            
            // 订阅
            orderController.$order
                .sink { [weak self] order in
                    guard let self else { return }
                    
                    
                    if order.items.isEmpty {
                        self.showingOrderButton = false
                        self.priceText = "¥0.0"
                        
                        self.itemsCount = 0
                    } else {
                        self.showingOrderButton = true
                        self.priceText = "¥\(String(format: "%.1f", order.total))"
                        
                        self.itemsCount = order.items.count
                    }
                }
                .store(in: &cancellables)
        }
        
        func toggleOrderItemsSheet() {
            showingOrderItems.toggle()
        }
    }
}
