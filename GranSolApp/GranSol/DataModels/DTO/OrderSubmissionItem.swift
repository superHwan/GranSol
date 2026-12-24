//
//  OrderSubmissionItem.swift
// 提交订单的单项

import Foundation

struct OrderSubmissionItem: Codable {
    let menuItemID: UUID // 服务端业务匹配
    let quantity: Int
    let name: String // 仅用于日志/报错展示
}

extension OrderSubmissionItem: Equatable {
    static func == (lhs: OrderSubmissionItem, rhs: OrderSubmissionItem) -> Bool {
        lhs.menuItemID == rhs.menuItemID
    }
}
