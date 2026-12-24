import Vapor

// 订单库预留记录
struct OrderReservation: Content {
    let reservationID: UUID // 客户端提供，用于后续确认/释放
    let items: [ReservedItem]
    let createdAt: Date
    let expiresAt: Date // 预留过期时间，15分钟
}
