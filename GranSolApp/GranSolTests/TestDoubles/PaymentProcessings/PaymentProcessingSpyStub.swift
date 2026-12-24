//
//  PaymentProcessingSpyStub.swift
// 测试重试按钮：失败-成功

@testable import GranSol

class PaymentProcessingSpyStub: PaymentProcessing {
    private(set) var receivedOrder: Order?
    private(set) var processCalledCount = 0
    
    var stubError: Error? // 空-支付成功；非空-支付失败
    
    func process(order: Order) async throws {
        processCalledCount += 1
        
        receivedOrder = order
        
        // 模拟支付失败
        if let stubError {
            throw stubError
        }
        
        // 模拟支付成功
    }
}
