//
//  MenuItemFetchingStub.swift

@testable import GranSol

class MenuItemFetchingStub: MenuItemFetching {
    private var result: Result<MenuItem, Error>
    
    init(returning result: Result<MenuItem, Error>) {
        self.result = result
    }
    
    func fetchDishOfTheDay() async throws -> MenuItem {
        try result.get()
    }
}
