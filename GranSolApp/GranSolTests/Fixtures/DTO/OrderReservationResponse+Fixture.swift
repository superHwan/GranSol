//
//  OrderReservationResponse+Fixture.swift

@testable import GranSol
import Foundation

extension OrderReservationResponse {
    static func fixture(
        isSuccess: Bool = true,
        reservationID: UUID = UUID(),
        insufficientItems: [InsufficientStockItem] = []
    ) -> OrderReservationResponse {
        OrderReservationResponse(
            isSuccess: isSuccess,
            reservationID: reservationID,
            insufficientItems: insufficientItems
        )
    }
}
