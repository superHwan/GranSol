//
//  BannerFetchingStub.swift

@testable import GranSol

class BannerFetchingStub: BannerFetching {
    private var result: Result<[BannerItem], Error>
    
    init(returning result: Result<[BannerItem], Error>) {
        self.result = result
    }
    
    func fetchBanners() async throws -> [BannerItem] {
        return try result.get()
    }
}
