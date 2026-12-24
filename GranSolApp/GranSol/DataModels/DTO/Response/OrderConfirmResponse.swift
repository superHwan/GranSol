// confirmOrder 返回

struct OrderConfirmResponse: Codable, BaseResponse {
    let isSuccess: Bool
    let message: String
}

extension OrderConfirmResponse: Equatable {
    
}
