//
//  StockReservingStub.swift
@testable import GranSol
import Foundation

class StockReservingStub: StockReserving {
    private let orderSubmissionResult: Result<OrderReservationResponse, Error>
    private let confirmReservationResult: Result<OrderConfirmResponse, Error>
    private let releaseReservationResult: Result<OrderReleaseResponse, Error>
    
    init(orderSubmissionResult: Result<OrderReservationResponse, Error> = .success(.init(isSuccess: true, reservationID: UUID(), insufficientItems: [])),
         confirmReservationResult: Result<OrderConfirmResponse, Error> = .success(.init(isSuccess: true, message: "")),
         releaseReservationResult: Result<OrderReleaseResponse, Error> = .success(.init(isSuccess: true))
    ) {
        self.orderSubmissionResult = orderSubmissionResult
        self.confirmReservationResult = confirmReservationResult
        self.releaseReservationResult = releaseReservationResult
    }
    
    func reserveStock(_ order: OrderSubmission) async throws -> OrderReservationResponse {
        try orderSubmissionResult.get()
    }
    
    func confirmReservation(reservationID: UUID) async throws -> OrderConfirmResponse {
        try confirmReservationResult.get()
    }
    
    func releaseReservation(reservationID: UUID) async throws -> OrderReleaseResponse {
        try releaseReservationResult.get()
    }
}
