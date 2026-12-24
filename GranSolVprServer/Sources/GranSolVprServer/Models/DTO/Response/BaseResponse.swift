import Vapor

protocol BaseResponse: Content {
    var isSuccess: Bool { get }
}
