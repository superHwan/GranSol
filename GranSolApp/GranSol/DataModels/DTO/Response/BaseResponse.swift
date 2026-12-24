

protocol BaseResponse: Decodable {
    var isSuccess: Bool { get }
}
