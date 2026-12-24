//
//  APIClient.swift
import Foundation
import Combine
import UIKit

final class APIClient: APIFetching, ObservableObject {
    let networkFetching: NetworkFetching
    let basePath: String
    let decoder: JSONDecoder
    
    init(basePath: String = "http://localhost:8080/gransol",
         networkFetching: NetworkFetching = URLSession.shared,
         decoder: JSONDecoder = JSONDecoder()) {
        self.basePath = basePath
        self.networkFetching = networkFetching
        self.decoder = decoder
    }
    
    /// 获取完整菜单
    func fetchMenu() async throws -> [MenuItem] {
        try await get(fromPath: Endpoints.menu.path)
    }
    
    /// 获取当日特别菜品
    func fetchDishOfTheDay() async throws -> MenuItem {
        try await get(fromPath: Endpoints.dishOfTheDay.path)
    }
    
    /// 预留库存（下单前锁定库存）
    func reserveStock(_ order: OrderSubmission) async throws -> OrderReservationResponse {
        try await post(fromPath: Endpoints.reserveStock.path, body: order)
    }
    
    /// 确认订单，扣减库存（支付成功）
    func confirmReservation(reservationID: UUID) async throws -> OrderConfirmResponse {
        let body = ConfirmOrderRequest(reservationID: reservationID)
        return try await post(fromPath: Endpoints.confirmOrder.path, body: body)
    }
    
    /// 释放预留库存（支付失败 / 用户取消）
    func releaseReservation(reservationID: UUID) async throws -> OrderReleaseResponse {
        let body = ConfirmOrderRequest(reservationID: reservationID)
        return try await post(fromPath: Endpoints.releaseStock.path, body: body)
    }
    
    /// 轮播图数据
    func fetchBanners() async throws -> [BannerItem] {
        try await get(fromPath: Endpoints.banners.path)
    }
    
    /// 图片数据
    func fetchImage(fromPath path: String) async throws -> Data {
        try await fetchRaw(fromPath: path)
    }
    
    /// 原始 Data
    private func fetchRaw(
        fromPath path: String
    ) async throws -> Data {
        let suffixPath = path.hasPrefix("/") ? path : "/".appending(path) // 处理无 / 的情况
        let fullPath = basePath.appending(suffixPath) // 规避特殊字符的转译问题
        
        let request = URLRequest(url: URL(string: fullPath)!)
        return try await networkFetching.load(request)
    }
    
    /// JSON
    private func sendRequest<Body: Encodable, Response: Decodable>(
        fromPath path: String,
        method: HTTPMethod,
        body: Body? = nil
    ) async throws -> Response {
        let suffixPath = path.hasPrefix("/") ? path : "/".appending(path) // 处理无 / 的情况
        let fullPath = basePath.appending(suffixPath) // 规避特殊字符的转译问题
        // 配置请求
        var request = URLRequest(url: URL(string: fullPath)!)
        request.httpMethod = method.rawValue
        
        if let body {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type") // 解码器
            request.httpBody = try JSONEncoder().encode(body) // 数据
        }
        
        let data = try await networkFetching.load(request)
        return try decoder.decode(Response.self, from: data)
    }
    
    func get<T: Decodable>(fromPath path: String) async throws -> T {
        try await sendRequest(fromPath: path, method: .get, body: Optional<Never>.none)
    }
    
    func post<Body: Encodable, Response: Decodable>(fromPath path: String, body: Body) async throws -> Response {
        try await sendRequest(fromPath: path, method: .post, body: body)
    }
}
