//
//  OrderSubmission.swift
// 整个订单提交报文

struct OrderSubmission: Codable {
    let items: [OrderSubmissionItem]
}

extension OrderSubmission: Equatable {
    
}
