//
//  StockReservingSpy.swift
// 记录数据后，抛异常
@testable import GranSol
import Foundation

class StockReservingSpy: StockReserving {
    private(set) var orderSubmission: OrderSubmission?
    private(set) var reservationID: UUID?
    
    func reserveStock(_ order: OrderSubmission) async throws -> OrderReservationResponse {
        self.orderSubmission = order
        
        return OrderReservationResponse(
            isSuccess: true,
            reservationID: UUID(),
            insufficientItems: []
        )
    }
    
    func confirmReservation(reservationID: UUID) async throws -> OrderConfirmResponse {
        self.reservationID = reservationID
        
        return OrderConfirmResponse(isSuccess: true, message: "")
    }
    
    func releaseReservation(reservationID: UUID) async throws -> OrderReleaseResponse {
        self.reservationID = reservationID
        
        return OrderReleaseResponse(isSuccess: true)
    }
}
