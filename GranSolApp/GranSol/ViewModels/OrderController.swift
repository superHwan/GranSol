//
//  OrderController.swift
// 注意：变更要生成全新 Order 实例，以触发 UI 更新

import Combine
import Foundation

@MainActor
class OrderController: ObservableObject {
    @Published private(set) var order: Order
    
    private let orderStoring: OrderStoring
    
    init(orderStoring: OrderStoring = UserDefaults.standard) {
        self.orderStoring = orderStoring
        self.order = orderStoring.getOrder()
    }
    
    /// 增量叠加；不存在则新建OrderItem；只允许传入 quantity >=1，不会删除条目
    func addToOrder(item: MenuItem, quantity: Int = 1) {
        guard quantity >= 1 else { return }
        
        var orderItems = order.items
        
        if let index = orderItems.firstIndex(where: { orderItem in
            orderItem.item == item
        }) { // 存在
            orderItems[index].quantity += quantity // 新增下单数量
        } else { // 不存在
            // 无：新增菜品
            orderItems.append(OrderItem(item: item, quantity: quantity))
        }
        
        // 更新订单
        updateOrder(Order(items: orderItems))
    }
    
    /// 调整已有菜品数量：增量加减 1；数量 = 0 自动删除该菜品条目
    func  adjustQuantity(for item: MenuItem, delta: Int) {
        var orderItems = order.items
        
        let index = orderItems.firstIndex { orderItem in
            orderItem.item == item
        }! // 实例必存在
        
        let newQuantity = orderItems[index].quantity + delta
        
        // 更新数量
        if newQuantity <= 0 { // 情况一：修改后数量 <= 0，移除当前菜品
            orderItems.remove(at: index)
        } else if newQuantity <= item.stock { // 情况二：修改后数量 > 0 且已有总数<=最大值，修改当前菜品数量
            orderItems[index].quantity = newQuantity
        }
        // 更新订单
        updateOrder(Order(items: orderItems))
    }
    
    func isItemInOrder(_ item: MenuItem) -> Bool {
        for orderItem in order.items {
            if orderItem.item == item {
                return true
            }
        }
        return false
    }
    
    
    @discardableResult
    func removeFromOrder(item: MenuItem) -> Bool {
        var orderItems = order.items
        
        // 待删除对象所在索引
        guard let removedIndex = orderItems.firstIndex(where: { orderItem in
            orderItem.item == item
        }) else {
            return false
        }
        
        orderItems.remove(at: removedIndex)
        
        // 更新 order
        updateOrder(Order(items: orderItems))
        return true
    }
    
    func reset() {
        updateOrder(Order(items: []))
    }
    
    private func updateOrder(_ newOrder: Order) {
        orderStoring.updateOrder(newOrder)
        order = newOrder
    }
}
