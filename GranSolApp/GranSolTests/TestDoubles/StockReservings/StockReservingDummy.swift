//
//  StockReservingDummy.swift
@testable import GranSol
import Foundation

class StockReservingDummy: StockReserving {
    func reserveStock(_ order: OrderSubmission) async throws -> OrderReservationResponse {
        return OrderReservationResponse(isSuccess: true, reservationID: UUID(), insufficientItems: [])
    }
    
    func confirmReservation(reservationID: UUID) async throws -> OrderConfirmResponse {
        return OrderConfirmResponse(isSuccess: true, message: "")
    }
    
    func releaseReservation(reservationID: UUID) async throws -> OrderReleaseResponse {
        return OrderReleaseResponse(isSuccess: true)
    }
}
