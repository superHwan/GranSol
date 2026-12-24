//
//  InsufficientStockItem.swift
//  GranSol
// 库存不足的菜品详情
import Vapor

struct InsufficientStockItem: Content {
    let menuItemId: UUID
    let name: String
    let availableStock: Int // 当前剩余库存
}
