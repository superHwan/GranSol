//
//  Order.swift

struct Order {
    let items: [OrderItem]
    
    var total: Double {
        items.reduce(0.0) { $0 + $1.subTotal }
    }
}

extension Order {
    var flyPaymentsPayload: [String : [String]] {
        let itemNames = items.map { $0.item.name }
        
        return ["items": itemNames]
    }
}

extension Order: Equatable {}

extension Order: Codable {}
