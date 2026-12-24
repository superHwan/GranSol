//
//  BannerFetchingDummy.swift
@testable import GranSol

class BannerFetchingDummy: BannerFetching {
    func fetchBanners() async throws -> [BannerItem] {
        return []
    }
}
