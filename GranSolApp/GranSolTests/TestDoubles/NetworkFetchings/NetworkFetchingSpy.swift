//
//  NetworkFetchingSpy.swift
// 记录 request（网络请求）后抛异常，缩短调用
// 用 actor，读 request 要 await

@testable import GranSol
import Foundation

final class NetworkFetchingSpy: NetworkFetching, @unchecked Sendable {
    private(set) var receivedRequest: URLRequest?
    
    func load(_ request: URLRequest) async throws -> Data {
        self.receivedRequest = request
        
        throw URLError(.badURL)
    }
}
