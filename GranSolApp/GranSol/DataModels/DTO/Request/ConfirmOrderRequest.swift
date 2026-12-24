import Foundation

// confirmOrder 请求体
struct ConfirmOrderRequest: Codable, Equatable {
    let reservationID: UUID
}
