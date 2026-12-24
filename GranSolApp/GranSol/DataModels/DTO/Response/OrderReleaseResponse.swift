
struct OrderReleaseResponse: Codable, BaseResponse {
    let isSuccess: Bool
}

extension OrderReleaseResponse: Equatable {}
