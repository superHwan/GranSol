//
//  NetworkFetchingSpyStub.swift
//  GranSol

@testable import GranSol
import Foundation

final class NetworkFetchingSpyStub: NetworkFetching, @unchecked Sendable {
    private(set) var receivedRequest: URLRequest?
    private let result: Result<Data, Error>
    
    init(result: Result<Data, Error>) {
        self.result = result
    }
    
    func load(_ request: URLRequest) async throws -> Data {
        self.receivedRequest = request
        return try result.get()
    }
}
