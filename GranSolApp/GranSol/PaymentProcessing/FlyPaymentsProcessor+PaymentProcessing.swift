//
//  FlyPaymentsProcessor+PaymentProcessing.swift
import FlyPayments

extension FlyPaymentsProcessor: PaymentProcessing {
    func process(order: Order) async throws {
        try await withCheckedThrowingContinuation { continuation in
            processPayment(
                payload: [:],
                onSuccess: {
                    continuation.resume()
                },
                onFailure: { error in
                    continuation.resume(throwing: error)
                }
            )
        }
    }
}

/*
 pretend the SDK documentation says payload should be a dictionary with an array of all the names in the order under the `item` keys:
 [ "items": [ "Arancini Balls", "Penne all'Arrabiata" ] ]
 */
