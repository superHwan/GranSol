import Vapor

// confirmOrder 返回

struct OrderConfirmResponse: Content, BaseResponse {
    let isSuccess: Bool
    let message: String
}
