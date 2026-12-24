//
//  APIClientPlaceholder.swift
// 生产用占位符，后续替换为 APIClient

import Foundation
import Combine
import UIKit

final class APIClientPlaceholder: APIFetching, ObservableObject {
    // MenuFetching
    let menu: [MenuItem]
    // MenuItemFetching
    let dishOfTheDay: MenuItem
    // StockReserving
    let reservationResponse: OrderReservationResponse
    let confirmResponse: OrderConfirmResponse
    let releaseResponse: OrderReleaseResponse
    let banners: [BannerItem]
    
    init(menu: [MenuItem] = sampleMenu,
         dishOfTheDay: MenuItem = MenuItem.previewSampleMain,
         banners: [BannerItem] = BannerItem.previewBanners,
         reservationResponse: OrderReservationResponse = OrderReservationResponse(isSuccess: true, reservationID: UUID(), insufficientItems: []),
         confirmResponse: OrderConfirmResponse = OrderConfirmResponse(isSuccess: true, message: ""),
         releaseResponse: OrderReleaseResponse = OrderReleaseResponse(isSuccess: true)
    ) {
        self.menu = menu
        self.dishOfTheDay = dishOfTheDay
        self.banners = banners
        self.reservationResponse = reservationResponse
        self.confirmResponse = confirmResponse
        self.releaseResponse = releaseResponse
    }
    
    // MARK: MenuFetching
    func fetchMenu() async throws -> [MenuItem] {
        try await Task.sleep(for: .milliseconds(500)) // 睡眠 500 ms，模拟网络获取
        return menu
    }
    
    func fetchDishOfTheDay() async throws -> MenuItem {
//        try await Task.sleep(for: .milliseconds(500))
        
        return dishOfTheDay
    }
    
    // MARK: StockReserving
    func reserveStock(_ order: OrderSubmission) async throws -> OrderReservationResponse {
        return reservationResponse
    }
    
    func confirmReservation(reservationID: UUID) async throws -> OrderConfirmResponse {
        return confirmResponse
    }
    
    func releaseReservation(reservationID: UUID) async throws -> OrderReleaseResponse {
        return releaseResponse
    }
    
    // MARK: BannerFetching
    func fetchBanners() async throws -> [BannerItem] {
        return banners
    }
    
    // MARK: ImageFetching
    func fetchImage(fromPath path: String) async throws -> Data {
        return UIImage(systemName: "photo")!.pngData()!
    }
}
