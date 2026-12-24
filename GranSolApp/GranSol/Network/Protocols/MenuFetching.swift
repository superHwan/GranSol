//
//  MenuFetching.swift

protocol MenuFetching {
    func fetchMenu() async throws -> [MenuItem]
}
