import Vapor

// reserveStock 返回
struct OrderReservationResponse: Content, BaseResponse {
    let isSuccess: Bool
    let reservationID: UUID? // 库存充足时，预留成功则有值
    let insufficientItems: [InsufficientStockItem] // 库存不足
}
