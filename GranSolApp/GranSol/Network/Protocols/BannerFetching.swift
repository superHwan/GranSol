//
//  BannerFetching.swift

protocol BannerFetching {
    func fetchBanners() async throws -> [BannerItem]
}
