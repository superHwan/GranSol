import Foundation

// releaseStock 请求体
struct ReleaseOrderRequest: Encodable {
    let reservationID: UUID
}
