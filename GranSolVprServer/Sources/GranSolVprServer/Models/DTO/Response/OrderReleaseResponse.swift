import Vapor

struct OrderReleaseResponse: Content, BaseResponse {
    let isSuccess: Bool
}
