//
//  OrderReleaseResponse+Fixture.swift

@testable import GranSol

extension OrderReleaseResponse {
    static func fixture(
        isSuccess: Bool = true
    ) -> OrderReleaseResponse {
        OrderReleaseResponse(isSuccess: isSuccess)
    }
}
