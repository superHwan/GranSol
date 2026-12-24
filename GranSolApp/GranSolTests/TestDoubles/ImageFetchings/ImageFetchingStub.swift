//
//  ImageFetchingStub.swift

@testable import GranSol
import Foundation

class ImageFetchingStub: ImageFetching {
    private var result: Result<Data, Error>
    
    init(returning result: Result<Data, Error>) {
        self.result = result
    }
    
    func fetchImage(fromPath path: String) async throws -> Data {
        return try result.get()
    }
}
