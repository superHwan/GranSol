//
//  UserDefaults+OrderStoring.swift

import Foundation

@MainActor
extension UserDefaults: OrderStoring {
    func getOrder() -> Order {
        guard let data = data(forKey: orderKey),
              let order = try? JSONDecoder().decode(Order.self, from: data) else {
            // 首次保存
            let order = Order(items: [])
            updateOrder(order)
            
            return order
        }
        return order
    }
    
    func updateOrder(_ newOrder: Order) {
        guard let encodedData = try? JSONEncoder().encode(newOrder) else {
            return
        }
        setValue(encodedData, forKey: orderKey)
    }
}

@MainActor
fileprivate var orderKey = "order"
