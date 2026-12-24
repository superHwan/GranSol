//
//  BannerCarouselList.ViewModel.swift
// 待解决的问题：两个协议指向同一个对象（APIClient），接收同一实例的两次传入，观感不佳；使用 typealias 又会稍许影响测试时，两个协议的 Test Doubles 的使用
import Combine
import RemoteData
import UIKit

extension BannerCarouselList {
    @MainActor
    class ViewModel: ObservableObject {
        
        @Published private(set) var banners: RemoteData<[BannerItem], Error> = .notAsked
        
        private let bannerFetching: BannerFetching
        private let imageFetching: ImageFetching
        
        init(bannerFetching: BannerFetching,
             imageFetching: ImageFetching
        ) {
            self.bannerFetching = bannerFetching
            self.imageFetching = imageFetching
        }
        
        // MARK: 获取[BannerItem]
        func loadBanners() {
            Task { [weak self] in
                guard let self else { return }
                
                do {
                    try await fetchBanners()
                } catch {
                    banners = .failure(error)
                }
            }
        }
        
        private func fetchBanners() async throws {
            banners = .loading
            
            let fetchedBanners = try await bannerFetching.fetchBanners()
            banners = .success(fetchedBanners)
        }
        
        func retry() {
            loadBanners()
        }
        
        
        // MARK: 获取图片
        func fetchImage(fromPath path: String) async throws -> UIImage {
            do {
                let imageData = try await imageFetching.fetchImage(fromPath: path)
                
//                guard let image = try? UIImage.resizeWithvImage(imageData, to: CGSize(width: 150, height: 250)) else {
//                    throw ImageError.uiImageCreationError
//                }
                
                guard let image = UIImage(data: imageData) else {
                    throw ImageError.uiImageCreationError
                }
                
                return image
            } catch {
                throw error
            }
        }
        
        // MARK: 轮播图
        func nextBannerId(after currentId: BannerItem.ID?) -> BannerItem.ID? {
            guard case .success(let bannerItems) = banners,
                  !bannerItems.isEmpty else {
                return nil
            }
            
            // 无滚动id，本轮不自动滚动（无异常，不进入该段）
            guard let currentId,
                  let currentIndex = bannerItems.firstIndex(where: { $0.id == currentId }) else {
                return nil
            }
            
            let nextIndex = (currentIndex + 1) % bannerItems.count
            return bannerItems[nextIndex].id
        }
        
        @Published var targetMenuItem: MenuItem?
        
        func setTargetMenuItem(from bannerDestination: BannerDestination, resolve: (BannerDestination) -> MenuItem?) {
            targetMenuItem = resolve(bannerDestination)
        }
        
        // 测试用，否则必须要经 loadBanners() 才能设值
        #if DEBUG
        func setBannersForTesting(_ value: RemoteData<[BannerItem], Error>) {
            self.banners = value
        }
        #endif
    }
}
/*
 // 消除 “传入同一个实例两次” 的观感别扭
 typealias BannerImageFetching = BannerFetching & ImageFetching
 
 private let fetcher: BannerImageFetching
 
 init(fetcher: BannerImageFetching) {
     self.fetcher = fetcher
 }
 */
