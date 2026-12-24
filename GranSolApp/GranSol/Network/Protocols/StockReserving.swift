//
//  StockReserving.swift

import Foundation

protocol StockReserving {
    /// 预留库存（下单前锁定库存）
    func reserveStock(_ order: OrderSubmission) async throws -> OrderReservationResponse
    
    /// 确认订单，扣减库存（支付成功）
    func confirmReservation(reservationID: UUID) async throws -> OrderConfirmResponse
    
    /// 释放预留库存（支付失败 / 用户取消）
    func releaseReservation(reservationID: UUID) async throws -> OrderReleaseResponse
}
