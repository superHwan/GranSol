//
//  NetworkFetching.swift

import Foundation

protocol NetworkFetching: Sendable {
    func load(_ request: URLRequest) async throws -> Data
}
