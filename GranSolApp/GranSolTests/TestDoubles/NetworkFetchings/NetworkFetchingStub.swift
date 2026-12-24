//
//  NetworkFetchingStub.swift

@testable import GranSol
import Foundation

struct NetworkFetchingStub: NetworkFetching {
    private let result: Result<Data, Error>
    
    init(result: Result<Data, Error>) {
        self.result = result
    }
    
    func load(_ request: URLRequest) async throws -> Data {
        try await Task.sleep(for: .milliseconds(500)) // emulate the async behavior
        
        switch result {
        case .success(let data):
            return data
        case .failure(let error):
            throw error
        }
    }
}
