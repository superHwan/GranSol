//
//  MenuFetchingStub.swift
// 可发布多个值

@testable import GranSol

class MenuFetchingStub: MenuFetching {
    private var results: [Result<[MenuItem], Error>]
    
    init(returning result: Result<[MenuItem], Error>) {
        self.results = [result]
    }
    
    init(returning results: [Result<[MenuItem], Error>]) {
        self.results = results
    }
    
    func fetchMenu() async throws -> [MenuItem] {
        guard let result = results.first else { fatalError() }
        results = Array(results.dropFirst()) // 更新可使用的数据
        
        return try result.get()
    }
}

