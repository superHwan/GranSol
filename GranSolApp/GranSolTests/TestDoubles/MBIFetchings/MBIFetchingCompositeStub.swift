//
//  MBIFetchingCompositeStub.swift

@testable import GranSol
import Foundation

class MBIFetchingCompositeStub: MenuFetching, BannerFetching, ImageFetching {
    let menuFetching: MenuFetchingStub
    let bannerFetching: BannerFetchingStub
    let imageFetching: ImageFetchingStub
    
    init(menuFetching: MenuFetchingStub, bannerFetching: BannerFetchingStub, imageFetching: ImageFetchingStub) {
        self.menuFetching = menuFetching
        self.bannerFetching = bannerFetching
        self.imageFetching = imageFetching
    }
    
    func fetchMenu() async throws -> [MenuItem] {
        try await menuFetching.fetchMenu()
    }
    
    func fetchBanners() async throws -> [BannerItem] {
        try await bannerFetching.fetchBanners()
    }
    
    func fetchImage(fromPath path: String) async throws -> Data {
        try await imageFetching.fetchImage(fromPath: path)
    }
}
