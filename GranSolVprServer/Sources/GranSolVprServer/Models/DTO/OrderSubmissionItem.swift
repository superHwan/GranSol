//
//  OrderSubmissionItem.swift
// 提交订单的单项
import Vapor

struct OrderSubmissionItem: Content {
    let menuItemID: UUID // 服务端业务匹配
    let quantity: Int
    let name: String // 仅用于日志/报错展示
}
