import Vapor

// releaseStock 请求体
struct ReleaseOrderRequest: Content {
    let reservationID: UUID
}
