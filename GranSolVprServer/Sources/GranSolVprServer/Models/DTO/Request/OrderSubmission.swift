//
//  OrderSubmission.swift
// 整个订单提交报文
import Vapor

struct OrderSubmission: Content {
    let items: [OrderSubmissionItem]
}
