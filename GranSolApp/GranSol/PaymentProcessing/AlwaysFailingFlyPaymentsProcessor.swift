//
//  AlwaysFailingFlyPaymentsProcessor.swift
// simulate the error payment flow

import Foundation

struct AlwaysFailingFlyPaymentsProcessor: PaymentProcessing {
    private let error: Error
    
    // throw NSError(domain: "test", code: 1)
    init(
        error: Error = NSError(
            domain: "payment error",
            code: 1,
            userInfo: [NSLocalizedDescriptionKey : "Payment preview failure"])
    ) {
        self.error = error
    }
    
    func process(order: Order) async throws {
        throw error
    }
}
