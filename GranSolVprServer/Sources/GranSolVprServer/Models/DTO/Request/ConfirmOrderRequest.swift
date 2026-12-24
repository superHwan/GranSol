import Vapor

// confirmOrder 请求体
struct ConfirmOrderRequest: Content {
    let reservationID: UUID
}
