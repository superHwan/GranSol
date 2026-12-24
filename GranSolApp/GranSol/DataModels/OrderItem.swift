//
//  OrderItem.swift
import Foundation

struct OrderItem: Identifiable {
    var id = UUID()
    let item: MenuItem
    var quantity: Int = 1
    
    var subTotal: Double {
        item.price * Double(quantity)
    }
}

extension OrderItem: Equatable, Codable {
    
    enum CodingKeys: CodingKey {
        case item, quantity
    }
}
