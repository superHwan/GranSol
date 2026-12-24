//
//  InsufficientStockItem.swift
//  GranSol
// 库存不足的菜品详情

import Foundation

struct InsufficientStockItem: Codable {
    let menuItemId: UUID
    let name: String
    let availableStock: Int // 当前剩余库存
}

extension InsufficientStockItem: Equatable {
    
}
