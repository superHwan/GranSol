//
//  OrderConfirmResponse+Fixture.swift
@testable import GranSol

extension OrderConfirmResponse {
    static func fixture(
        isSuccess: Bool = true,
        message: String = "a message"
    ) -> OrderConfirmResponse {
        OrderConfirmResponse(isSuccess: isSuccess, message: message)
    }
}
