// 待完成：reset() 后应将 OrderItemsSheet 和 OrderButton 一起关闭
import Combine

extension OrderItemsSheet {
    @MainActor
    class ViewModel: ObservableObject {
        @Published private(set) var items: [OrderItem] = []
        @Published private(set) var countText: String = "已选购0件"
        let resetButtonSymbolName = "trash"
        
        private let orderController: OrderController
        private var cancellables = Set<AnyCancellable>()
        
        init(orderController: OrderController) {
            self.orderController = orderController
            
            orderController.$order
                .sink { order in
                    if order.items.isEmpty {
                        self.countText = "已选购0件"
                        self.items = []
                    } else {
                        self.countText = "已选购\(order.items.count)件"
                        self.items = order.items
                    }
                }
                .store(in: &cancellables)
        }
        
        func reset() {
            orderController.reset()
        }
    }
}
