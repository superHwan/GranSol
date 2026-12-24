//
//  PaymentProcessingDummy.swift

@testable import GranSol

struct PaymentProcessingDummy: PaymentProcessing {
    func process(order: Order) async throws { }
}

