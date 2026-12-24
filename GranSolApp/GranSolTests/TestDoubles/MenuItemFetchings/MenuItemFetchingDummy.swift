//
//  MenuItemFetchingDummy.swift

@testable import GranSol

class MenuItemFetchingDummy: MenuItemFetching {
    
    func fetchDishOfTheDay() async throws -> MenuItem {
        return .fixture()
    }
}
