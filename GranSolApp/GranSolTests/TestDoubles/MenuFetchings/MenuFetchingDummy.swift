//
//  MenuFetchingDummy.swift

@testable import GranSol

class MenuFetchingDummy: MenuFetching {
    func fetchMenu() async throws -> [MenuItem] {
        return []
    }
}

